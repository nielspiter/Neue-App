import SwiftUI
import SwiftData
import PhotoCore

/// Start: das eigene Tier groß, ein Ring an der Stelle, um die es geht, ein Satz dazu und genau ein nächster Schritt.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Pet.createdAt) private var all: [Pet]
    /// Auf Start geht es nur um lebende Tiere; die Akte eines verstorbenen steht unter „Akte“.
    private var pets: [Pet] { all.filter { !$0.hasPassed } }
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var sheet: HomeSheet?
    @State private var path: [HealthCheck] = []
    @State private var askCheckup = false
    /// Neue Gestaltung: Seiten, auf denen der Kopf des Tiers angeschnitten wäre, mit der Höhe, bei der das gemessen wurde.
    @State private var tightPages: [String: CGFloat] = [:]

    let onCheck: (SetupRequest) -> Void

    enum HomeSheet: String, Identifiable {
        case addPet, food, monthly, photo
        var id: String { rawValue }
    }

    private var pet: Pet? { pets.first { $0.id.uuidString == selectedRaw } ?? pets.first }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Bei großer Schrift ist das Feld niedrig: Der Kopf beginnt unter dem Knopf für das andere Tier.
    private var headTop: CGFloat { isLarge ? 58 : 0 }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if let pet { page(pet) } else { empty }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HealthCheck.self) { CheckDetailView(check: $0, onCheck: onCheck) }
            .sheet(item: $sheet) { item in
                switch item {
                case .addPet: PetEditor(pet: nil)
                case .food: FoodCheckView(petID: pet?.id)
                case .monthly: if let pet { MonthlyCheckView(pet: pet) }
                case .photo: if let pet { PetPhotoSheet(pet: pet) }
                }
            }
            .onAppear {
                if UserDefaults.standard.bool(forKey: "shotMonthly") { sheet = .monthly }
                if UserDefaults.standard.bool(forKey: "shotFood") { sheet = .food }
            }
        }
    }

    private var empty: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Button { sheet = .addPet } label: {
                    ExamplePet().frame(height: isLarge ? 249 : 400).background(StageBackdrop()).clipped()
                }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 14) {
                    Text(T(all.isEmpty ? "home.noPet.title" : "passed.home.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T(all.isEmpty ? "home.noPet.body" : "passed.home.body")).font(AppFont.body).foregroundStyle(Palette.muted)
                    Button(T("pet.add")) { sheet = .addPet }.buttonStyle(.primary)
                    Button(T("home.food")) { sheet = .food }.buttonStyle(SoftButtonStyle())
                        .accessibilityIdentifier("home.food")
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 24)
        }
        .paper(top: Palette.stage)
    }

    // MARK: Seite

    private func page(_ pet: Pet) -> some View {
        let mine = checks.filter { $0.petID == pet.id }
        let groups = SpotGroup.make(mine)
        let concerns = OnboardingStore.load().list("concerns").compactMap { BodyArea(rawValue: $0) }
        let step = NextStep.of(mine, concerns: concerns, species: pet.species)
        let now = moment(pet, checks: mine, step: step)
        let pageKey: String = boldKey(pet, now: now)
        let found: BoldSpot? = LookVariant.shown(lookRaw) == .bold ? boldSpot(pet, now: now) : nil
        let isTight: Bool = tightPages[pageKey] != nil
        let spot: BoldSpot? = isTight ? nil : found
        // Neue Gestaltung, aber zu wenig Platz für den Kopf (iPhone SE): bisheriges Bild, dazu Lupe und Beschriftung.
        let tight: BoldSpot? = isTight ? found : nil
        return GeometryReader { geo in
            ScrollView {
                if let spot {
                    boldPage(pet, spot: spot, groups: groups, now: now, available: geo.size)
                } else if let tight, now.isPair, !isLarge, let look = usualLook(pet) {
                    tightPage(pet, look: look, spot: tight, groups: groups, now: now, height: geo.size.height)
                } else if now.isPair && !isLarge {
                    appointmentPage(pet, groups: groups, now: now, height: geo.size.height)
                } else {
                    usualPage(pet, groups: groups, now: now, available: geo.size)
                }
            }
            .onChange(of: geo.size.height) { _, height in
                // Die Seite ist höher geworden: Vielleicht passt der Kopf jetzt.
                if let tight = tightPages[pageKey], height > tight + 1 { tightPages[pageKey] = nil }
            }
        }
        .paper(top: spot == nil ? Palette.stage : Palette.page)
        .bottomAction(when: isLarge && now.isPinned) { mainAction(now) }
    }

    // MARK: Neue Gestaltung

    /// `nil` = Notfall, kein Tierfoto, kein Foto der Stelle oder kein sicherer Punkt: Dann gilt der bisherige Aufbau.
    private func boldSpot(_ pet: Pet, now: Moment) -> BoldSpot? {
        guard let anchors = pet.anchors, let image = PictureCache.image(pet.portraitID, data: { pet.portrait }) else { return nil }
        let photo = PetLook(image: image, isCutout: false, anchors: anchors)
        let cutout: PetLook? = PetLook(pet).flatMap { $0.isCutout ? $0 : nil }
        if case .emergency = now.action { return nil }
        if let check = now.check {
            guard let point = pet.photoPoint(check), let detail = PictureCache.photo(check) else { return nil }
            return BoldSpot(photo: photo, cutout: cutout, point: point, detail: detail, color: check.urgency.color,
                            name: Spots.shortName(check, species: pet.species), source: T("home.photoAgo", Dates.ago(check.date)),
                            finding: check.headline)
        }
        guard case .look(let area) = now.action, let point = anchors.point(area, side: nil) else { return nil }
        // Grau: nur ein Vorschlag. Die Farben der Dringlichkeit gehören den Befunden.
        return BoldSpot(photo: photo, cutout: cutout, point: point, color: Palette.done, name: Spots.areaName(area, pet.species),
                        source: T("home.fromPhoto"))
    }

    /// Alles, wovon die Höhe des Bildes abhängt, außer der Seite selbst.
    private func boldKey(_ pet: Pet, now: Moment) -> String {
        let check: String = now.check?.id.uuidString ?? now.title
        return [pet.id.uuidString, pet.portraitID, check, now.title, now.line, String(describing: typeSize)].joined(separator: "|")
    }

    /// Erst wenn die Texte stehen, ist die Höhe des Bildes bekannt. Wäre der Kopf darin angeschnitten, gilt der bisherige Aufbau.
    private func measureBold(_ size: CGSize, spot: BoldSpot, key: String, page: CGFloat) {
        guard size.width > 0, size.height > 100 else { return }
        if BoldStartMath.isTooTight(spot.photo.anchors, spot: spot.point, hasCutout: spot.cutout != nil, size: size) { tightPages[key] = page }
    }

    private func boldPage(_ pet: Pet, spot: BoldSpot, groups: [SpotGroup], now: Moment, available: CGSize) -> some View {
        let metrics = BoldStartMetrics(height: available.height, isLarge: isLarge)
        let likely = CGSize(width: available.width, height: metrics.likelyPicture)
        let isRight: Bool = BoldStartMath.isRight(spot.photo.anchors, spot: spot.point, hasCutout: spot.cutout != nil, size: likely,
                                                  diameter: metrics.loupe)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                PetHeader(pet: pet, pets: pets, onSelect: { selectedRaw = $0.id.uuidString }, onAdd: { sheet = .addPet }, tint: Palette.field)
                    .padding(.top, metrics.headerTop)
                    .padding(.bottom, metrics.headerBottom)
                    .fixedSize(horizontal: false, vertical: true)
                GeometryReader { space in
                    if space.size.height > 100 {
                        BoldStage(spot: spot, size: space.size, diameter: metrics.loupe, isRight: isRight,
                                  onTap: { startAt($0, pet: pet) }, onOpen: { openBold(now, pet: pet) }) { place in
                            boldRings(pet, groups: groups, now: now, place: place, size: space.size)
                        }
                    }
                    Color.clear
                        .onChange(of: space.size, initial: true) { _, size in
                            measureBold(size, spot: spot, key: boldKey(pet, now: now), page: available.height)
                        }
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: metrics.leastPicture, maxHeight: metrics.mostPicture)
                .layoutPriority(1)
                .zIndex(1)
                VStack(alignment: .leading, spacing: 0) {
                    boldCaption(spot, now: now, metrics: metrics, isRight: isRight)
                    boldHeading(now, metrics: metrics).padding(.top, metrics.headingTop)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                Spacer(minLength: metrics.gap)
                VStack(alignment: .leading, spacing: metrics.actionGap) {
                    if !isLarge { mainAction(now) }
                    boldSmallActions(pet, now: now)
                    freeLeft
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.bottom, metrics.bottom)
            }
            .frame(minHeight: isLarge ? nil : available.height)
            VStack(alignment: .leading, spacing: 16) {
                if now.check != nil, !now.offersChecks { secondary(pet) }
                due(pet)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    /// Lupe oder Beschriftung angetippt: der Eintrag in der Akte, ohne Befund der vorgeschlagene Check.
    private func openBold(_ now: Moment, pet: Pet) {
        if let check = now.check {
            path.append(check)
        } else if case .look(let area) = now.action {
            onCheck(SetupRequest(petID: pet.id, area: area))
        }
    }

    /// Weitere offene Stellen als kleine Ringe, wie bisher. Unter der Lupe und am großen Ring ist kein Platz.
    private func boldRings(_ pet: Pet, groups: [SpotGroup], now: Moment, place: BoldStartMath.Place, size: CGSize) -> some View {
        let mainID: UUID? = now.check?.id
        let open: [SpotGroup] = groups.filter { group in
            guard group.isOpen, group.latest.area != .figure else { return false }
            return !group.checks.contains { $0.id == mainID }
        }
        return ForEach(open) { group in
            if let point = pet.photoPoint(group.relevant), hasRoom(place.stage.place(point), place: place, size: size) {
                ringButton(group.relevant, group.urgency, diameter: 28, pet: pet).position(place.stage.place(point))
            }
        }
    }

    private func hasRoom(_ spot: CGPoint, place: BoldStartMath.Place, size: CGSize) -> Bool {
        let toLoupe: CGFloat = hypot(spot.x - place.loupe.x, spot.y - place.loupe.y)
        let toRing: CGFloat = hypot(spot.x - place.ring.x, spot.y - place.ring.y)
        let field = CGRect(origin: .zero, size: size).insetBy(dx: 20, dy: 20)
        return field.contains(spot) && toLoupe > place.diameter / 2 + 20 && toRing > 42
    }

    /// Bei großer Schrift steht die Beschriftung unter der Lupe statt daneben.
    @ViewBuilder
    private func boldCaption(_ spot: BoldSpot, now: Moment, metrics: BoldStartMetrics, isRight: Bool) -> some View {
        if isLarge {
            boldCaptionText(spot, now: now).padding(.top, metrics.overhang + 8)
        } else {
            let gap: CGFloat = metrics.loupe + 10
            boldCaptionText(spot, now: now)
                .padding(isRight ? .trailing : .leading, gap)
                .frame(minHeight: metrics.overhang - metrics.captionTop, alignment: .top)
                .padding(.top, metrics.captionTop)
        }
    }

    @ViewBuilder
    private func boldCaptionText(_ spot: BoldSpot, now: Moment) -> some View {
        if let check = now.check {
            Button { path.append(check) } label: { BoldCaption(spot: spot) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(T("home.open.hint"))
        } else {
            BoldCaption(spot: spot).accessibilityElement(children: .combine)
        }
    }

    private func boldHeading(_ now: Moment, metrics: BoldStartMetrics) -> some View {
        let isSmall: Bool = metrics.isCompact && !isLarge
        let smallTitle: Font = AppFont.text(metrics.isShort ? .title3 : .title2, .semibold)
        let titleFont: Font = isSmall ? smallTitle : AppFont.title
        let textFont: Font = isSmall ? AppFont.small : AppFont.body
        let line: String = now.boldLine
        return VStack(alignment: .leading, spacing: isSmall ? 3 : 5) {
            Text(now.title).font(titleFont).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .wholeWords(now.title, isTitle: true)
            if let check = now.check, !now.saysUrgency {
                DotLine(level: check.urgency, text: check.urgency.title)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            if !line.isEmpty {
                Text(line).font(textFont).foregroundStyle(Palette.muted)
                    .wholeWords(line)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Zwei kleine Knöpfe in einer Reihe: beim Termin wie bisher, sonst „Neue Stelle“ und „Futter prüfen“.
    @ViewBuilder
    private func boldSmallActions(_ pet: Pet, now: Moment) -> some View {
        if now.isPair {
            smallActions(now)
        } else if now.asksVet, let check = now.check {
            Button(T("next.vet.done")) { markVet(check) }
                .buttonStyle(SoftButtonStyle(isSmall: true))
                .fixedSize(horizontal: false, vertical: true)
        } else {
            let layout = isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button(T("home.newSpot")) { onCheck(SetupRequest(petID: pet.id)) }
                Button(T("home.food")) { sheet = .food }
                    .accessibilityIdentifier("home.food")
            }
            .buttonStyle(SoftButtonStyle(isSmall: true))
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Bisherige Gestaltung

    private func usualPage(_ pet: Pet, groups: [SpotGroup], now: Moment, available: CGSize) -> some View {
        // Ein langer Titel (Französisch) braucht zwei Zeilen: Dann ist das Bild niedriger, und beide Knöpfe bleiben über der Leiste.
        let room: CGFloat = now.title.count > 28 ? 330 : 270
        let tall: CGFloat = min(441, max(250, available.height - room))
        let tagged = tagFits(pet, now: now, size: CGSize(width: available.width, height: isLarge ? 216 : tall))
        // Passt das Schild nicht ins Bild, steht die Dringlichkeit als eigene Zeile im Text und braucht dort Platz.
        let fits: Bool = now.check == nil || now.saysUrgency || tagged
        let height: CGFloat = isLarge ? 216 : (fits ? tall : max(250, tall - 56))
        let size = CGSize(width: available.width, height: height)
        return VStack(alignment: .leading, spacing: 0) {
            field(pet, picture(pet, groups: groups, now: now, tagged: tagged, size: size).frame(height: height))
            words(pet, now: now, tagged: tagged)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
        }
    }

    /// Ein Termin steht aus: Bild, Titel, Satz, Anruf und zwei kleine Knöpfe füllen genau den Platz über der Leiste. Alles Weitere folgt beim Rollen.
    private func appointmentPage(_ pet: Pet, groups: [SpotGroup], now: Moment, height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                field(pet, GeometryReader { space in
                    if space.size.height > 100 { picture(pet, groups: groups, now: now, tagged: false, size: space.size) }
                })
                .frame(minHeight: 250, maxHeight: .infinity)
                VStack(alignment: .leading, spacing: 16) {
                    heading(now, tagged: false)
                    mainAction(now)
                    smallActions(now)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
            }
            .frame(minHeight: height)
            VStack(alignment: .leading, spacing: 16) {
                freeLeft
                secondary(pet)
                due(pet)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    /// Neue Gestaltung auf dem iPhone SE mit offenem Termin: der Kopf ganz und groß unter der Tierwahl, die Lupe unten links, daneben Stelle,
    /// Alter des Fotos und Befund. Alles bis zur Zeile mit den Gratis-Checks passt über die Leiste.
    private func tightPage(_ pet: Pet, look: PetLook, spot: BoldSpot, groups: [SpotGroup], now: Moment, height: CGFloat) -> some View {
        let metrics = BoldStartMetrics(height: height, isLarge: false)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                field(pet, GeometryReader { space in
                    if space.size.height > 100 { tightPicture(pet, look: look, groups: groups, now: now, metrics: metrics, size: space.size) }
                })
                .frame(minHeight: metrics.leastPicture + BoldStartMath.headerReach, maxHeight: .infinity)
                .overlay(alignment: .bottomLeading) {
                    Button { openBold(now, pet: pet) } label: {
                        SpotPhoto(image: spot.detail, color: spot.color, diameter: metrics.loupe, width: 5)
                            .background(Circle().fill(Palette.page).padding(-4))
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, BoldStartMath.margin)
                    .offset(y: metrics.overhang)
                    // Dasselbe steht in Worten daneben.
                    .accessibilityHidden(true)
                }
                .zIndex(1)
                VStack(alignment: .leading, spacing: 0) {
                    boldCaption(spot, now: now, metrics: metrics, isRight: false)
                    boldHeading(now, metrics: metrics).padding(.top, metrics.headingTop)
                    VStack(alignment: .leading, spacing: metrics.actionGap) {
                        mainAction(now)
                        smallActions(now)
                        freeLeft
                    }
                    .padding(.top, metrics.gap + 4)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.bottom, metrics.bottom)
            }
            .frame(minHeight: height)
            VStack(alignment: .leading, spacing: 16) {
                secondary(pet)
                due(pet)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    /// Das Tier mit den Ringen offener Stellen, soweit sie im Bild und nicht unter der Lupe liegen.
    private func tightPicture(_ pet: Pet, look: PetLook, groups: [SpotGroup], now: Moment, metrics: BoldStartMetrics, size: CGSize) -> some View {
        let stage: PhotoStage = BoldStartMath.besideLoupe(look.anchors, isCutout: look.isCutout, size: size, diameter: metrics.loupe)
        let loupe: CGPoint = BoldStartMath.loupeCenter(size, diameter: metrics.loupe, isRight: false)
        let mainID: UUID? = now.check?.id
        let open: [SpotGroup] = groups.filter { $0.isOpen && $0.latest.area != .figure }
        return ZStack(alignment: .topLeading) {
            PetPhoto(look: look, stage: stage) { startAt($0, pet: pet, example: DemoPet.usual[pet.portraitID]) }
            ForEach(open) { group in
                if let point = usualPoint(group.relevant, pet: pet) {
                    let at: CGPoint = stage.place(point)
                    let isMain: Bool = group.checks.contains { $0.id == mainID }
                    if isInside(at, size), hypot(at.x - loupe.x, at.y - loupe.y) > metrics.loupe / 2 + 24 {
                        ringButton(group.relevant, group.urgency, diameter: isMain ? 40 : 28, pet: pet).position(at)
                    }
                }
            }
        }
        .frame(width: size.width, height: size.height)
    }

    /// Das Feld hinter dem Tier mit dem Knopf für das andere Tier.
    private func field<Picture: View>(_ pet: Pet, _ picture: Picture) -> some View {
        picture
            .background(StageBackdrop())
            .clipped()
            .overlay(alignment: .top) {
                PetHeader(pet: pet, pets: pets, onSelect: { selectedRaw = $0.id.uuidString }, onAdd: { sheet = .addPet })
                    .padding(.top, 8)
            }
    }

    /// Was gerade zählt: Titel, ein Satz, ein Knopf.
    private struct Moment {
        enum Action { case emergency, vet, appointment(HealthCheck), followUp(HealthCheck), look(BodyArea), photo }
        var title: String
        var line: String
        var detail = ""
        var check: HealthCheck?
        /// Die Dringlichkeit steht schon im Titel, dann bekommt der Ring kein Schild.
        var saysUrgency = false
        var action: Action
        var asksVet = false

        /// Beim Notfall stehen zwei Knöpfe im Text; festgehalten würden sie bei großer Schrift alles verdecken.
        var isPinned: Bool { if case .emergency = action { return false } else { return true } }
        /// Ein Termin steht aus: der Anruf gefüllt, darunter Kontrollfoto und „War beim Tierarzt“ klein in einer Reihe.
        var isPair: Bool { if case .appointment = action { return true } else { return false } }
        /// Neue Gestaltung: „Neue Stelle“ und „Futter prüfen“ stehen schon als kleine Knöpfe da.
        var offersChecks: Bool { !isPair && !asksVet }

        /// Neue Gestaltung: Der Befund steht schon an der Lupe, hier folgt nur der Rat.
        var boldLine: String {
            guard let check else { return line }
            switch action {
            case .appointment: return check.visitStaysAdvised ? line : check.urgency.advice
            case .followUp: return T("plan.follow.d")
            case .emergency, .vet, .look, .photo: return detail
            }
        }
    }

    private func moment(_ pet: Pet, checks: [HealthCheck], step: NextStep) -> Moment {
        switch step {
        case .vet(let id):
            if let check = checks.first(where: { $0.id == id }) {
                return Moment(title: check.urgency.title, line: line(check), detail: check.urgency.advice, check: check, saysUrgency: true,
                              action: check.urgency == .emergency ? .emergency : .vet, asksVet: true)
            }
        case .followUp(let id):
            if let check = checks.first(where: { $0.id == id }) {
                return Moment(title: T("next.follow"), line: line(check), check: check, action: .followUp(check))
            }
        case .appointment(let id):
            if let check = checks.first(where: { $0.id == id }) {
                // Ob es besser aussieht, sagt das Kontrollfoto nicht sicher: Hier steht nur, dass der Besuch empfohlen bleibt.
                return Moment(title: check.urgency.title, line: check.visitStaysAdvised ? T("home.from.still") : line(check),
                              check: check, saysUrgency: true, action: .appointment(check))
            }
        case .look(let area):
            return look(area, pet: pet, checks: checks)
        }
        return look(.eye, pet: pet, checks: checks)
    }

    private func look(_ area: BodyArea, pet: Pet, checks: [HealthCheck]) -> Moment {
        let name = Spots.areaName(area, pet.species)
        let waiting = checks.first { $0.isOpen && $0.followUpDate != nil && !$0.followUpDone }
        if let waiting, let date = waiting.followUpDate {
            return Moment(title: T("plan.follow", Dates.weekday(date)), line: line(waiting), detail: T("next.round.d", name), check: waiting,
                          action: .look(area))
        }
        if pet.portrait == nil {
            return Moment(title: T("pet.photo.title", pet.displayName), line: T("pet.photo.body"), action: .photo)
        }
        return Moment(title: checks.isEmpty ? T("home.first.title") : T("home.status.ok"),
                      line: checks.isEmpty ? T("home.first.body") : T("next.round.d", name), action: .look(area))
    }

    /// „Gerötete Stelle an der Lefze, vor 3 Tagen.“
    private func line(_ check: HealthCheck) -> String {
        T("home.from", check.headline.trimmingCharacters(in: CharacterSet(charactersIn: " .!")), Dates.ago(check.date))
    }

    // MARK: Bild

    /// Das Tier im bisherigen Aufbau. Nur der Beispielhund der neuen Gestaltung hat dafür ein eigenes Bild.
    private func usualLook(_ pet: Pet) -> PetLook? { DemoPet.usual[pet.portraitID] ?? PetLook(pet) }

    /// Die Stelle auf genau diesem Bild.
    private func usualPoint(_ check: HealthCheck, pet: Pet) -> PhotoPoint? {
        guard let example = DemoPet.usual[pet.portraitID] else { return pet.photoPoint(check) }
        return example.anchors.point(check.area, side: check.side)
    }

    private func isInside(_ place: CGPoint, _ size: CGSize) -> Bool {
        CGRect(origin: .zero, size: size).insetBy(dx: 30, dy: 36).contains(place)
    }

    /// Liegt die Stelle weiter unten (Pfote, Bauch), bleibt der Kopf groß, und das Foto der Stelle steht im Ring daneben.
    private func closeUp(_ look: PetLook, pet: Pet, now: Moment, size: CGSize) -> UIImage? {
        guard look.isCutout, let check = now.check, let spot = usualPoint(check, pet: pet),
              !isInside(PhotoStage.head(look.anchors, isCutout: true, in: size, below: headTop).place(spot), size) else { return nil }
        return PictureCache.photo(check)
    }

    /// Der Kopf groß. Liegt die Stelle weiter unten und gibt es kein Foto davon, steht das ganze Tier da: Der Ring muss zu sehen sein.
    private func stage(_ look: PetLook, spot: PhotoPoint?, size: CGSize) -> PhotoStage {
        let head = PhotoStage.head(look.anchors, isCutout: look.isCutout, in: size, below: headTop)
        guard let spot, !isInside(head.place(spot), size) else { return head }
        let box = CGRect(x: 24, y: 58, width: size.width - 48, height: size.height - 58 - 16)
        return PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
    }

    @ViewBuilder
    private func picture(_ pet: Pet, groups: [SpotGroup], now: Moment, tagged: Bool, size: CGSize) -> some View {
        if let look = usualLook(pet) {
            let detail = closeUp(look, pet: pet, now: now, size: size)
            let stage = self.stage(look, spot: detail == nil ? now.check.flatMap { usualPoint($0, pet: pet) } : nil, size: size)
            let main = now.check.flatMap { check in groups.first { $0.checks.contains { $0.id == check.id } } }
            let ring = now.check.flatMap { usualPoint($0, pet: pet) }.map { stage.place($0) }
            ZStack(alignment: .topLeading) {
                PetPhoto(look: look, stage: stage) { startAt($0, pet: pet, example: DemoPet.usual[pet.portraitID]) }
                ForEach(groups.filter { $0.isOpen && $0.id != main?.id && $0.latest.area != .figure }) { group in
                    if let point = usualPoint(group.relevant, pet: pet), isInside(stage.place(point), size) {
                        ringButton(group.relevant, group.urgency, diameter: 28, pet: pet).position(stage.place(point))
                    }
                }
                if let detail, let check = now.check {
                    let side: CGFloat = min(112, size.height * 0.27)
                    Button { path.append(check) } label: {
                        SpotPhoto(image: detail, color: check.urgency.color, diameter: side, width: 5).contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(Spots.name(check, species: pet.species)), \(check.urgency.title)")
                    .accessibilityHint(T("home.open.hint"))
                    .position(x: 20 + side / 2, y: size.height - 18 - side / 2)
                } else if let ring, let check = now.check {
                    ringButton(check, check.urgency, diameter: isLarge ? 40 : 62, pet: pet).position(ring)
                    if tagged {
                        tag(check.urgency)
                            .offset(x: min(max(ring.x - 26, 12), size.width - 200), y: ring.y + 46)
                    }
                }
            }
            .frame(width: size.width, height: size.height)
        } else {
            Button { sheet = .photo } label: {
                VStack(spacing: 18) {
                    PhotoCircle(symbol: "camera", diameter: min(220, size.height * 0.5))
                    if !isLarge {
                        Text(T("pet.photo.tip")).font(AppFont.small).foregroundStyle(Palette.muted)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                }
                .padding(.top, 52)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("pet.photo.action", pet.displayName))
        }
    }

    /// Das Schild steht unter dem Ring und verdeckt ihn nie; ohne Platz steht die Dringlichkeit im Text.
    private func tagFits(_ pet: Pet, now: Moment, size: CGSize) -> Bool {
        guard !isLarge, !now.saysUrgency, let check = now.check, let look = usualLook(pet), let point = usualPoint(check, pet: pet),
              closeUp(look, pet: pet, now: now, size: size) == nil else { return false }
        let ring = stage(look, spot: point, size: size).place(point)
        return ring.y > 60 && ring.y + 46 + 58 <= size.height - 8
    }

    private func tag(_ level: Urgency) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            UrgencyDot(level: level)
            Text(level.title).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Color(hex: 0x10233A))
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.10), radius: 10, y: 3)
        .frame(width: 188, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func ringButton(_ check: HealthCheck, _ level: Urgency, diameter: CGFloat, pet: Pet) -> some View {
        Button { path.append(check) } label: {
            SpotRing(color: level.color, diameter: diameter, width: diameter > 40 ? 4.5 : 3.5)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(Spots.name(check, species: pet.species)), \(level.title)")
        .accessibilityHint(T("home.open.hint"))
    }

    /// Tippen auf das Tier: genau dort beginnt der neue Check.
    /// `example`: Getippt wurde auf das Beispielbild, dessen Punkte nicht zum Foto des Tiers gehören. Dann zählt nur der Bereich.
    private func startAt(_ point: PhotoPoint, pet: Pet, example: PetLook? = nil) {
        guard let anchors = example?.anchors ?? pet.anchors else { return }
        Haptics.tick()
        let hit = Spots.hit(point, anchors: anchors, current: .skin, side: nil, reach: 0.045)
        let photoSpot: PhotoSpot? = example == nil ? hit.point.flatMap { pet.spot(at: $0) } : nil
        onCheck(SetupRequest(petID: pet.id, area: hit.area, side: hit.side, photoSpot: photoSpot))
    }

    // MARK: Text und Knöpfe

    private func words(_ pet: Pet, now: Moment, tagged: Bool) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            heading(now, tagged: tagged)
            if !isLarge || !now.isPinned { mainAction(now) }
            smallActions(now)
            if now.asksVet, let check = now.check {
                Button(T("next.vet.done")) { markVet(check) }.buttonStyle(SoftButtonStyle())
            }
            freeLeft
            secondary(pet)
            due(pet)
        }
    }

    private func heading(_ now: Moment, tagged: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(now.title).font(AppFont.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .wholeWords(now.title, isTitle: true)
            if let check = now.check, !now.saysUrgency, !tagged {
                // Bei größter Schrift muss das Urteil ganz über dem festen Knopf stehen.
                DotLine(level: check.urgency, text: check.urgency.title)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
            if let check = now.check {
                Button { path.append(check) } label: { lineText(now.line).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("home.open.hint"))
            } else {
                lineText(now.line)
            }
            if !now.detail.isEmpty {
                Text(now.detail).font(AppFont.small).foregroundStyle(Palette.muted)
                    .wholeWords(now.detail)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func lineText(_ text: String) -> some View {
        Text(text).font(AppFont.body).foregroundStyle(Palette.muted)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .wholeWords(text)
    }

    @ViewBuilder
    private func mainAction(_ now: Moment) -> some View {
        switch now.action {
        case .emergency:
            EmergencyActions()
        case .appointment:
            callButton
        case .vet:
            if let url = Contact.phoneURL(vetPhone) {
                Button { openURL(url) } label: { label(T("emergency.callVet"), "phone") }.buttonStyle(.primary)
            } else {
                Button(T("vet.find")) { openURL(Contact.practiceMapURL) }.buttonStyle(.primary)
            }
        case .followUp(let check):
            Button { onCheck(SetupRequest(followUp: check)) } label: { label(T("plan.follow.action"), "camera") }.buttonStyle(.primary)
        case .look(let area):
            Button { onCheck(SetupRequest(petID: pet?.id, area: area)) } label: {
                label(T("next.round.action", Spots.areaName(area, pet?.species ?? .other)), "camera")
            }
            .buttonStyle(.primary)
        case .photo:
            Button { sheet = .photo } label: { label(T("pet.photo.action", pet?.displayName ?? T("pet.yours")), "camera") }.buttonStyle(.primary)
        }
    }

    /// Solange der empfohlene Termin aussteht, ist der Anruf die einzige gefüllte Aktion.
    private var callButton: some View {
        Button { callPractice() } label: {
            label(Contact.phoneURL(vetPhone) == nil ? T("vet.find") : T("result.call"), "phone")
        }
        .buttonStyle(.primary)
        .accessibilityIdentifier("home.call")
        // Der Knopf steht bei großer Schrift unten fest und darf die Seite nicht verdecken.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Kontrollfoto und „War beim Tierarzt“: klein und grau in einer Reihe, bei großer Schrift untereinander.
    @ViewBuilder
    private func smallActions(_ now: Moment) -> some View {
        if case .appointment(let check) = now.action {
            let layout = isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button(T("plan.follow.action")) { onCheck(SetupRequest(followUp: check)) }
                    .accessibilityIdentifier("home.followUp")
                Button(T("next.vet.done")) { markVet(check) }
                    .accessibilityIdentifier("home.vetDone")
            }
            .buttonStyle(SoftButtonStyle(isSmall: true))
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func callPractice() {
        openURL(Contact.phoneURL(vetPhone) ?? Contact.practiceMapURL)
    }

    @ViewBuilder
    private func label(_ title: String, _ symbol: String) -> some View {
        if isLarge { Text(title) } else { Label(title, systemImage: symbol) }
    }

    private func secondary(_ pet: Pet) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 13))
        return layout {
            Button(T("home.newSpot")) { onCheck(SetupRequest(petID: pet.id)) }.buttonStyle(SoftButtonStyle())
            Button(T("home.food")) { sheet = .food }.buttonStyle(SoftButtonStyle())
                .accessibilityIdentifier("home.food")
        }
    }

    @ViewBuilder
    private var freeLeft: some View {
        if !core.purchases.hasAccess {
            Text(T("home.free", core.gate.freeScansLeft))
                .font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Vorsorge und Monatsblick stehen in der Akte; hier nur, wenn sie dran sind.
    private func due(_ pet: Pet) -> some View {
        let next = Triage.nextCheckup(last: pet.lastCheckup, ageGroup: pet.ageGroup)
        let checkupDue = next.map { $0 <= .now } ?? false
        let monthlyDue = MonthlyCheck.isDue(pet.checkIns, petCreated: pet.createdAt)
        return VStack(spacing: 0) {
            if checkupDue {
                Button { askCheckup = true } label: { LinkRow(title: T("checkup.title"), detail: T("checkup.due")) }
                    .buttonStyle(.plain)
                    .checkupDialog(pet, isPresented: $askCheckup)
            }
            if monthlyDue {
                Button { sheet = .monthly } label: { LinkRow(title: T("checkin.row"), detail: T("checkin.invite")) }
                    .buttonStyle(.plain)
            }
        }
    }

    private func markVet(_ check: HealthCheck) {
        guard CheckActions.finish(check, closes: false, context: context) else { return }
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges)
    }
}

/// Leere Seite: ein beschriftetes Beispiel, so groß wie später das eigene Tier. Die Ringe sind die Stellen zum Antippen.
private struct ExamplePet: View {
    @State private var look = DemoPet.dogLook()

    var body: some View {
        GeometryReader { geo in
            if let look {
                let stage = PhotoStage.head(look.anchors, isCutout: look.isCutout, in: geo.size)
                ZStack(alignment: .topLeading) {
                    PetPhoto(look: look, stage: stage)
                    AnchorDots(anchors: look.anchors, stage: stage)
                    Text(T("welcome.example")).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                        .padding(.leading, 24)
                        .padding(.top, 16)
                }
            }
        }
        .contentShape(Rectangle())
    }
}

/// Nachfrage zur Vorsorge: heute erledigt, Datum der letzten eintragen oder eine Praxis suchen. Auf Start und in der Akte gleich.
private struct CheckupDialog: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    let pet: Pet
    @Binding var isPresented: Bool
    @State private var entersDate = false
    @State private var notSaved = false

    func body(content: Content) -> some View {
        content.confirmationDialog(T("checkup.ask", pet.displayName), isPresented: $isPresented, titleVisibility: .visible) {
            Button(T("checkup.done")) {
                pet.lastCheckup = .now
                guard context.keep(tells: false) else {
                    notSaved = true
                    return
                }
                Haptics.success()
                core.notePositiveMoment()
                CareReminders.refresh(context)
                Achievements.evaluate(context: context, badges: badges)
            }
            Button(T("checkup.enter")) { entersDate = true }
            Button(T("vet.find")) { openURL(Contact.practiceMapURL) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: $entersDate) { CheckupDateSheet(pet: pet) }
        .saveAlert($notSaved)
    }
}

extension View {
    func checkupDialog(_ pet: Pet, isPresented: Binding<Bool>) -> some View {
        modifier(CheckupDialog(pet: pet, isPresented: isPresented))
    }
}
