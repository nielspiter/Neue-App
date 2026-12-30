import SwiftUI
import SwiftData
import PhotoCore

/// Akte eines Tiers: oben die Körperkarte mit den offenen Stellen, darunter erstes Foto und Kontrollfoto der wichtigsten Stelle. Weiteres Offene folgt als Zeile,
/// Erledigtes und Vorsorge liegen hinter zwei Zeilen.
struct HistoryView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""
    @State private var path: [HealthCheck] = []
    @State private var sheet: HistorySheet?
    /// Aus dem Figur-Blatt geöffneter Check: erst wenn das Blatt zu ist.
    @State private var openNext: HealthCheck?
    @State private var askCheckup = false

    let onCheck: (SetupRequest) -> Void

    enum HistorySheet: String, Identifiable {
        case done, care, monthly, report
        var id: String { rawValue }
    }

    /// Die Akte eines verstorbenen Tiers bleibt lesbar, wenn man es auswählt; von selbst steht ein lebendes da.
    private var pet: Pet? { pets.first { $0.id.uuidString == selectedRaw } ?? RecordRules.selected(selectedRaw, of: pets) ?? pets.first }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                if let pet { page(pet) } else { empty(nil).padding(.top, 12) }
            }
            .paper()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HealthCheck.self) { CheckDetailView(check: $0, onCheck: onCheck) }
            .sheet(item: $sheet, onDismiss: {
                if let check = openNext { path.append(check) }
                openNext = nil
            }) { item in
                if let pet { sheetPage(item, pet: pet) }
            }
            .onAppear {
                // Bildschirmfoto (`-shotDetail YES`): der neueste Check.
                if UserDefaults.standard.bool(forKey: "shotCare") { sheet = .care }
                if UserDefaults.standard.bool(forKey: "shotDetail"), path.isEmpty, let first = checks.first(where: { $0.petID == pet?.id }) {
                    path = [first]
                }
            }
        }
    }

    private func page(_ pet: Pet) -> some View {
        let mine = checks.filter { $0.petID == pet.id }
        let spots = SpotGroup.make(mine).filter { $0.latest.area != .figure }
        // Bei sehr großer Schrift stehen alle Stellen als Zeilen da.
        let look = isLarge || mine.isEmpty ? nil : PetLook(pet)
        let shown = look == nil ? [] : SpotGroup.speaking(spots, pet: pet)
        let shownIDs = Set(shown.map(\.id))
        let lead = isLarge ? nil : SpotGroup.lead(spots)
        let isOnMap: Bool = lead.map { shownIDs.contains($0.id) } ?? false
        // Mit nur einem Foto genügt die Karte; ohne Punkt am Tier steht die Stelle immer darunter.
        let pair = isOnMap && lead?.firstAndLatest.count == 1 ? nil : lead
        // Alles andere Offene steht als Zeile da und nie hinter einem Tippen.
        let open = listed(mine).filter { $0.isOpen && $0.id != lead?.id && !shownIDs.contains($0.id) }
        let done = listed(mine).filter { !$0.isOpen }
        return VStack(alignment: .leading, spacing: 0) {
            PetHeader(pet: pet, pets: pets, detail: pet.passedAt.map { T("passed.on", Dates.medium($0)) } ?? (spots.isEmpty ? "" : SpotGroup.summary(spots)), onSelect: { selectedRaw = $0.id.uuidString },
                      tint: Palette.field)
                .padding(.top, 8)
                .zIndex(1)
            if let look {
                SpotMap(pet: pet, look: look, groups: shown, quiet: spots.filter { !$0.isOpen && !shownIDs.contains($0.id) }, below: pair?.id) {
                    path.append($0)
                }
                .frame(height: mapHeight(look, count: shown.count, hasPair: pair != nil))
                .padding(.top, -8)
            }
            if let pair {
                SpotPair(group: pair, species: pet.species, isOnMap: isOnMap) { path.append($0) }
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
            }
            VStack(alignment: .leading, spacing: 22) {
                if mine.isEmpty, !pet.hasPassed { empty(pet) }
                VStack(spacing: 0) {
                    ForEach(open) { group in
                        Button { path.append(group.relevant) } label: { SpotRow(group: group, species: pet.species) }
                            .buttonStyle(.plain)
                    }
                    if !done.isEmpty {
                        Button { sheet = .done } label: { LinkRow(title: T(pet.hasPassed ? "passed.entries" : "history.doneSpots"), value: done.count.formatted(.number.locale(AppLang.locale))) }
                            .buttonStyle(.plain)
                    }
                    Button { sheet = .care } label: {
                        if pet.hasPassed {
                            LinkRow(title: T("history.care"))
                        } else {
                            LinkRow(title: T(shape(mine).isEmpty ? "history.checkup" : "history.care"), value: checkupText(pet), detail: finding(pet))
                        }
                    }
                    .buttonStyle(.plain)
                    Hairline()
                }
                if !mine.isEmpty || !pet.checkIns.isEmpty {
                    Button(T("history.report")) { sheet = .report }.buttonStyle(SoftButtonStyle())
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
    }

    /// Mit einer einzelnen Stelle bleibt über einem breiten Tier kein leeres Feld.
    private func mapHeight(_ look: PetLook, count: Int, hasPair: Bool) -> CGFloat {
        guard count == 1 else { return 470 }
        // Die zwei Fotos darunter sollen ohne Rollen zu sehen sein.
        if hasPair { return 330 }
        let subject: CGRect = look.isCutout ? look.anchors.subject.rect : PhotoBox.full.rect
        let ratio: CGFloat = max(subject.width, 0.02) * CGFloat(look.anchors.aspect) / max(subject.height, 0.02)
        return min(470, max(340, 218 / ratio + 70))
    }

    /// Figur mit Skalenwert, neueste zuerst.
    private func shape(_ mine: [HealthCheck]) -> [HealthCheck] { mine.filter { $0.bodyScore > 0 && $0.area == .figure } }

    /// Stellen als Zeilen; Figur ohne Skalenwert (andere Tierarten) zählt dazu, sonst hat sie ihren eigenen Verlauf.
    private func listed(_ mine: [HealthCheck]) -> [SpotGroup] {
        let hasShape = !shape(mine).isEmpty
        return SpotGroup.make(mine).filter { $0.latest.area != .figure || !hasShape }
    }

    /// Auffälliges aus dem Monatsblick steht schon in der Akte, nicht erst im Blatt.
    private func finding(_ pet: Pet) -> String {
        pet.findings(pet.checkIns).first.map { T($0) } ?? ""
    }

    @ViewBuilder
    private func sheetPage(_ item: HistorySheet, pet: Pet) -> some View {
        let mine = checks.filter { $0.petID == pet.id }
        switch item {
        case .monthly:
            MonthlyCheckView(pet: pet)
        case .done:
            HistorySheetPage {
                Text(T(pet.hasPassed ? "passed.entries" : "history.doneSpots")).font(AppFont.title).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 0) {
                    ForEach(listed(mine).filter { !$0.isOpen }) { group in
                        Button { leave(to: group.relevant) } label: { SpotRow(group: group, species: pet.species) }
                            .buttonStyle(.plain)
                    }
                    Hairline()
                }
            } onClose: { sheet = nil }
        case .care:
            HistorySheetPage { care(pet, shape: shape(mine)) } onClose: { sheet = nil }
        case .report:
            HistorySheetPage { ReportButtons(pet: pet, checks: mine) } onClose: { sheet = nil }
        }
    }

    /// Vorsorge, Monatsblick und die Figur im Verlauf.
    private func care(_ pet: Pet, shape: [HealthCheck]) -> some View {
        VStack(alignment: .leading, spacing: 28) {
            if !pet.hasPassed {
                VStack(spacing: 0) {
                    Button { askCheckup = true } label: { LinkRow(title: T("history.checkup"), value: checkupText(pet)) }
                        .buttonStyle(.plain)
                        .checkupDialog(pet, isPresented: $askCheckup)
                    Button { sheet = .monthly } label: { LinkRow(title: T("checkin.row"), detail: monthlyText(pet)) }
                        .buttonStyle(.plain)
                    Hairline()
                }
            }
            CareDates(pet: pet)
            WeightList(entries: pet.checkIns.filter { $0.weightKg > 0 })
            if !shape.isEmpty { BodyTrend(checks: shape) { leave(to: $0) } }
        }
    }

    /// Erst das Blatt schließen, dann den Eintrag öffnen.
    private func leave(to check: HealthCheck) {
        openNext = check
        sheet = nil
    }

    private func checkupText(_ pet: Pet) -> String {
        guard let next = Triage.nextCheckup(last: pet.lastCheckup, ageGroup: pet.ageGroup) else { return T("checkup.unknown") }
        return next <= .now ? T("checkup.due") : Dates.month(next)
    }

    private func monthlyText(_ pet: Pet) -> String {
        let entries = pet.checkIns
        if MonthlyCheck.isDue(entries, petCreated: pet.createdAt) { return T("checkin.invite") }
        if let finding = pet.findings(entries).first { return T(finding) }
        guard let last = entries.last else { return T("checkin.invite") }
        return T("checkin.last", Dates.medium(last.date))
    }

    /// Noch nichts in der Akte: das eigene Tier mit den Stellen zum Antippen, ohne Foto ein Beispiel, wie ein Eintrag aussieht.
    private func empty(_ pet: Pet?) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if pet == nil {
                Text(T("tab.history")).font(AppFont.title).foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .accessibilityAddTraits(.isHeader)
            }
            if !isLarge {
                EmptyRecordPicture(look: PetLook(pet)).frame(height: 350).padding(.horizontal, -24)
            }
            Text(T("history.empty.title")).font(AppFont.section).foregroundStyle(Palette.ink)
            Text(T("history.empty.body")).font(AppFont.body).foregroundStyle(Palette.muted)
            Button(T("history.empty.action")) { onCheck(SetupRequest(petID: pet?.id)) }.buttonStyle(.primary)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, pet == nil ? 24 : 0)
    }
}

private struct EmptyRecordPicture: View {
    let look: PetLook?
    @State private var example = DemoPet.pawLook()

    var body: some View {
        if let look {
            GeometryReader { geo in
                let box = CGRect(x: 24, y: 8, width: geo.size.width - 48, height: geo.size.height - 16)
                let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
                ZStack(alignment: .topLeading) {
                    PetPhoto(look: look, stage: stage)
                    AnchorDots(anchors: look.anchors, stage: stage, isSparse: true)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                WelcomePicture(look: example)
                WelcomeCaption().padding(.horizontal, 24)
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }
}

/// Blatt mit Schließen-Knopf für Figur und Bericht.
private struct HistorySheetPage<Content: View>: View {
    @ViewBuilder let content: () -> Content
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                content()
            }
            .padding(24)
        }
        .background(Palette.page.ignoresSafeArea())
        // Ein in diesem Blatt gelöschter Eintrag lässt sich hier zurückholen.
        .offersUndo()
        .presentationDetents([.medium, .large])
    }
}

extension SpotGroup {
    /// „1 Stelle offen, 2 erledigt“; zählt Stellen, nicht Fotos, und nicht die Figur.
    static func summary(_ spots: [SpotGroup]) -> String {
        let open = spots.filter(\.isOpen).count
        if open == 0 { return T("history.allDone", spots.count) }
        return open == spots.count ? T("history.allOpen", open) : T("history.count", open, spots.count - open)
    }

    /// Welche Stelle unter der Karte mit ihren Fotos steht: die dringendste offene, sonst die neueste.
    static func lead(_ spots: [SpotGroup]) -> SpotGroup? {
        let open = spots.filter(\.isOpen)
        guard let level = open.map(\.urgency).max() else { return spots.first }
        return open.first { $0.urgency == level }
    }

    /// Welche Stellen neben dem Tier sprechen: alles Offene, sonst nur die neueste erledigte.
    static func speaking(_ spots: [SpotGroup], pet: Pet) -> [SpotGroup] {
        let open = onPicture(spots.filter(\.isOpen), pet: pet)
        if !open.isEmpty { return open }
        return spots.first { pet.photoPoint($0.relevant) != nil }.map { [$0] } ?? []
    }

    /// Bis zu drei Stellen für das Bild: offene zuerst, dann die neuesten; angeordnet nach der Höhe am Tier, damit sich keine Linien kreuzen.
    static func onPicture(_ spots: [SpotGroup], pet: Pet) -> [SpotGroup] {
        let placed = spots.compactMap { group in pet.photoPoint(group.relevant).map { (group: group, y: $0.y) } }
        let open = placed.filter { $0.group.isOpen }, done = placed.filter { !$0.group.isOpen }
        return (open + done).prefix(3).sorted { $0.y < $1.y }.map { $0.group }
    }

    /// Erstes und neuestes Foto dieser Stelle; mit nur einem Foto steht es allein.
    var firstAndLatest: [HealthCheck] {
        guard let first = checks.last, first.id != latest.id else { return [latest] }
        return [first, latest]
    }
}

/// Das Tier mit bis zu drei sprechenden Stellen, jede als rundes Foto mit einer Linie zu ihrem Ring. Je weniger, desto größer.
private struct SpotMap: View {
    let pet: Pet
    let look: PetLook
    let groups: [SpotGroup]
    /// Erledigte Stellen: nur ein grauer Ring zum Antippen.
    let quiet: [SpotGroup]
    /// Diese Stelle steht mit beiden Fotos und Datum unter der Karte.
    let below: UUID?
    let onOpen: (HealthCheck) -> Void

    private var photo: CGFloat {
        switch groups.count {
        case 1: return 116
        case 2: return 88
        default: return 70
        }
    }

    /// Oberkante der Fotokreise je nach Anzahl. Ein einzelnes Foto steht auf der Höhe seiner Stelle, dann läuft die Linie nicht quer über das Tier.
    private func tops(_ rings: [CGPoint], height: CGFloat) -> [CGFloat] {
        switch groups.count {
        case 1: return [min(max((rings.first?.y ?? 0) - photo, 28), height - 232)]
        case 2: return [28, 250]
        default: return [12, 162, 314]
        }
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            // Rechts derselbe Rand wie bei den Fotos darunter.
            let box = CGRect(x: size.width * 0.42, y: 0, width: size.width * 0.58 - 24, height: size.height - 8)
            let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box)
            let scale = stage.ringScale(look.anchors)
            let tops = self.tops(groups.compactMap { pet.photoPoint($0.relevant) }.map { stage.place($0) }, height: size.height)
            ZStack(alignment: .topLeading) {
                // Zur Pfote läuft die Linie hinter dem Tier entlang, damit sie nicht das andere Vorderbein kreuzt.
                links(stage, tops: tops) { $0.latest.area == .paw && look.isCutout }
                PetPhoto(look: look, stage: stage)
                links(stage, tops: tops) { $0.latest.area != .paw || !look.isCutout }
                ForEach(quiet) { group in
                    if let point = pet.photoPoint(group.relevant) { quietRing(group, scale: scale).position(stage.place(point)) }
                }
                ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
                    if let point = pet.photoPoint(group.relevant) {
                        let ring = stage.place(point)
                        SpotRing(color: group.ringColor, diameter: radius(group, scale) * 2, width: 4 * scale, rim: 2.5 * scale).position(ring).allowsHitTesting(false)
                        entry(group).offset(x: 24, y: tops[index])
                    }
                }
            }
        }
    }

    private func radius(_ group: SpotGroup, _ scale: CGFloat) -> CGFloat { (group.isOpen ? 16 : 14) * scale }

    private func links(_ stage: PhotoStage, tops: [CGFloat], _ isShown: @escaping (SpotGroup) -> Bool) -> some View {
        let scale = stage.ringScale(look.anchors)
        return ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
            if isShown(group), let point = pet.photoPoint(group.relevant) {
                let start = CGPoint(x: 24 + photo / 2, y: tops[index] + photo / 2)
                LinkLine(from: start, to: stage.place(point), startGap: photo / 2 + 3, endGap: radius(group, scale) + 2,
                         color: group.ringColor, delay: Double(index) * 0.08)
            }
        }
    }

    private func quietRing(_ group: SpotGroup, scale: CGFloat) -> some View {
        Button { onOpen(group.relevant) } label: {
            SpotRing(color: Palette.done, diameter: 20 * scale, width: 3 * scale, rim: 2.5 * scale)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(Spots.name(group.latest, species: pet.species)), \(group.state)")
        .accessibilityHint(T("home.open.hint"))
    }

    private func entry(_ group: SpotGroup) -> some View {
        Button { onOpen(group.relevant) } label: {
            VStack(alignment: .leading, spacing: 2) {
                SpotPhoto(image: PictureCache.photo(group.latest), color: group.ringColor, diameter: photo, width: 4).padding(.bottom, 6)
                Text(Spots.shortName(group.latest, species: pet.species)).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(2)
                Text(group.state).font(AppFont.text(.subheadline)).foregroundStyle(Palette.ink)
                    .lineLimit(3)
                if group.id != below {
                    Text(Dates.day(group.latest.date)).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                        .lineLimit(1)
                }
            }
            .minimumScaleFactor(0.85)
            .multilineTextAlignment(.leading)
            .frame(width: 142, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Neben dem Tier ist nur begrenzt Platz; ab den Bedienungshilfe-Größen stehen die Stellen als Zeilen da.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .combine)
    }
}

/// Eine Stelle im Verlauf: erstes Foto und Kontrollfoto nebeneinander, darunter Datum, Stand und Befund.
private struct SpotPair: View {
    let group: SpotGroup
    let species: Species
    /// Name und Stand stehen schon auf der Körperkarte darüber.
    let isOnMap: Bool
    let onOpen: (HealthCheck) -> Void

    var body: some View {
        let shown = group.firstAndLatest
        VStack(alignment: .leading, spacing: 12) {
            if !isOnMap {
                Text(Spots.name(group.latest, species: species)).font(AppFont.section).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            HStack(alignment: .top, spacing: 12) {
                ForEach(shown) { check in
                    picture(check, title: title(check, of: shown))
                }
            }
            Button { onOpen(group.relevant) } label: { words.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityHint(T("home.open.hint"))
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func title(_ check: HealthCheck, of shown: [HealthCheck]) -> String {
        guard shown.count > 1 else { return "" }
        return T(check.id == shown[0].id ? "history.pair.first" : "history.pair.latest")
    }

    private func picture(_ check: HealthCheck, title: String) -> some View {
        Button { onOpen(check) } label: {
            VStack(alignment: .leading, spacing: 2) {
                photo(check).padding(.bottom, 6)
                if !title.isEmpty {
                    Text(title).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                }
                Text(Dates.day(check.date)).font(AppFont.small).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("home.open.hint"))
    }

    private func photo(_ check: HealthCheck) -> some View {
        Palette.field.frame(height: 172)
            .overlay {
                if let image = PictureCache.photo(check) {
                    Image(uiImage: image).resizable().scaledToFill()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .accessibilityHidden(true)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 4) {
            if group.isOpen, !isOnMap {
                DotLine(level: group.urgency, text: group.state)
            } else if !isOnMap {
                Text(group.state).font(AppFont.strong).foregroundStyle(Palette.muted)
            }
            Text(group.latest.headline.sentence).font(AppFont.body).foregroundStyle(Palette.ink)
            if group.latest.visitStaysAdvised {
                Text(T("next.vet.still")).font(AppFont.small).foregroundStyle(Palette.muted)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Eine Stelle: letztes Foto, Name, was zu sehen war, Stand.
struct SpotRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let group: SpotGroup
    let species: Species

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        VStack(spacing: 0) {
            Hairline()
            layout {
                SpotPhoto(image: PictureCache.photo(group.latest), color: group.ringColor, diameter: 60, width: 3)
                VStack(alignment: .leading, spacing: 4) {
                    Text(Spots.name(group.latest, species: species))
                        .font(AppFont.strong).foregroundStyle(Palette.ink)
                    Text(group.latest.headline).font(AppFont.small).foregroundStyle(Palette.ink)
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    if group.isOpen {
                        DotLine(level: group.urgency, text: state, font: AppFont.text(.subheadline, .semibold))
                    } else {
                        Text(state).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .combine)
    }

    private var state: String {
        let date = Dates.ago(group.latest.date)
        let head = group.state
        return group.checks.count > 1 ? "\(head) · \(date) · \(T("history.photos", group.checks.count))" : "\(head) · \(date)"
    }
}

/// Figur im Verlauf: Punkte auf einer Zeitlinie, das grüne Band ist der Bereich 4 bis 5.
struct BodyTrend: View {
    let checks: [HealthCheck]
    let onOpen: (HealthCheck) -> Void

    private var points: [HealthCheck] { Array(checks.prefix(7).reversed()) }

    var body: some View {
        TextSection(title: T("history.body")) {
            if let last = points.last {
                Text(BodyScore.label(last.bodyScore) + ", " + T("history.body.of", last.bodyScore)).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if points.count > 1 { chart }
            Text(T("history.body.note")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let last = points.last {
                Button(T("history.body.open")) { onOpen(last) }.buttonStyle(QuietButtonStyle())
            }
        }
    }

    private var chart: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let unit = geo.size.height / 9
                let step = geo.size.width / CGFloat(points.count)
                ZStack(alignment: .topLeading) {
                    Rectangle().fill(Urgency.watch.color.opacity(0.18)).frame(height: unit * 2).offset(y: unit * 4)
                    Path { path in
                        for (index, check) in points.enumerated() {
                            let point = position(check, index: index, step: step, unit: unit)
                            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
                        }
                    }
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    ForEach(Array(points.enumerated()), id: \.element.id) { index, check in
                        Circle().fill(Palette.ink).frame(width: 10, height: 10)
                            .position(position(check, index: index, step: step, unit: unit))
                    }
                }
            }
            .frame(height: 110)
            HStack(spacing: 0) {
                ForEach(points) { check in
                    Text("\(check.bodyScore)\n\(Dates.short(check.date))")
                        .font(AppFont.text(.caption)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(points.map { "\(Dates.short($0.date)): \($0.bodyScore)" }.joined(separator: ", "))
    }

    /// 9 liegt oben, 1 unten; jeder Wert in der Mitte seines Streifens.
    private func position(_ check: HealthCheck, index: Int, step: CGFloat, unit: CGFloat) -> CGPoint {
        CGPoint(x: step * (CGFloat(index) + 0.5), y: unit * (CGFloat(9 - check.bodyScore) + 0.5))
    }
}

/// Ein Check aus der Akte: was war, wie es weitergeht, was früher an derselben Stelle war, Notiz aus der Praxis.
struct CheckDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @Bindable var check: HealthCheck
    let onCheck: (SetupRequest) -> Void
    @State private var isGone = false
    @State private var showPhoto = false
    @State private var showSpot = false

    private var pet: Pet? { pets.first { $0.id == check.petID } }
    private var species: Species { pet?.species ?? .other }
    /// Freie Stelle von einem früheren Foto des Tiers: Sie wird nie still verschoben, der Nutzer zeigt sie neu.
    private var needsSpot: Bool {
        guard let pet, pet.anchors != nil else { return false }
        return check.area != .figure && pet.photoPoint(check) == nil
    }
    /// Andere Checks derselben Stelle, neueste zuerst.
    private var others: [HealthCheck] {
        let group = SpotGroup.make(checks.filter { $0.petID == check.petID }).first { $0.checks.contains { $0.id == check.id } }
        return (group?.checks ?? []).filter { $0.id != check.id }
    }

    var body: some View {
        ScrollView {
            // Nach dem Löschen läuft noch die Zurück-Bewegung: Einen gelöschten Eintrag darf niemand mehr lesen.
            if !isGone { content }
        }
        .background(Palette.page.ignoresSafeArea())
        .navigationTitle(isGone ? "" : Dates.medium(check.date))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive, action: delete) label: { Image(systemName: "trash") }
                    .accessibilityLabel(T("detail.delete"))
            }
        }
        // Die Notiz: Klappt das Sichern nicht, bleibt der Text stehen und wird wieder versucht.
        .onDisappear { if !isGone { context.keep(reverts: false) } }
        .fullScreenCover(isPresented: $showPhoto) {
            if !isGone, let image = PictureCache.photo(check) { WholePhoto(image: image) { showPhoto = false } }
        }
        .sheet(isPresented: $showSpot) { if !isGone, let pet { SpotPicker(pet: pet, check: check) } }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 26) {
            if let image = PictureCache.photo(check) {
                Button { showPhoto = true } label: {
                    SpotPhoto(image: image, color: check.isOpen ? check.urgency.color : Palette.done, diameter: 176, width: 6).contentShape(Circle())
                        // Nach dem Tierarzt kommt der Ring sichtbar zur Ruhe.
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.9), value: check.isOpen)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("result.photo"))
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            }
            VStack(alignment: .leading, spacing: 26) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(place).font(AppFont.small).foregroundStyle(Palette.muted)
                    DotLine(level: check.urgency, text: check.urgency.title, font: AppFont.title)
                        .accessibilityAddTraits(.isHeader)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    if !check.isOpen { Text(T(check.isResting ? "passed.kept" : "history.done")).font(AppFont.strong).foregroundStyle(Palette.muted) }
                }
                .fixedSize(horizontal: false, vertical: true)
                if needsSpot { Button(T("detail.point")) { showSpot = true }.buttonStyle(SoftButtonStyle()) }
                next
                let analysis = check.analysis
                TextSection(title: T("result.seen")) {
                    Sentences(items: [check.headline.sentence] + (analysis?.observations ?? []))
                }
                BodyScale(score: check.bodyScore, summary: analysis?.bodyCondition.summary ?? "")
                if let analysis {
                    if check.isOpen, !analysis.untilVet.isEmpty {
                        TextSection(title: check.urgency == .watch ? T("result.care") : T("result.now")) { Sentences(items: analysis.untilVet) }
                    }
                    if !analysis.warningSigns.isEmpty {
                        TextSection(title: T("result.warning"), tint: Palette.alarm) { Sentences(items: analysis.warningSigns) }
                    }
                    if !analysis.possibleCauses.isEmpty { CausesView(causes: analysis.possibleCauses) }
                }
                if !others.isEmpty { earlier }
                if !check.ownNote.isEmpty {
                    TextSection(title: T("detail.ownNote")) {
                        Text(check.ownNote).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    }
                }
                note
                VetDisclaimer()
            }
            .padding(.horizontal, 24)
        }
        .padding(.top, check.photo == nil ? 12 : 0)
        .padding(.bottom, 28)
    }

    private var place: String {
        let name = Spots.name(check, species: species)
        return check.petName.isEmpty ? name : "\(pet?.displayName ?? check.petName), \(name)"
    }

    @ViewBuilder
    private var next: some View {
        if check.isOpen {
            VStack(alignment: .leading, spacing: 18) {
                if check.urgency >= .noted, !check.vetVisited {
                    Text(check.urgency.advice).font(AppFont.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if check.urgency == .emergency { EmergencyActions() }
                }
                FollowUpLine(check: check)
                // Der Hauptknopf steht vor dem zweiten, damit er beim Öffnen ganz über der Leiste liegt.
                if check.followUpDate != nil, !check.followUpDone {
                    Button(T("plan.follow.action")) { onCheck(SetupRequest(followUp: check)) }.buttonStyle(.primary)
                }
                if check.urgency >= .soon, !check.vetVisited {
                    Button(T("next.vet.done"), action: markVet).buttonStyle(.secondary)
                }
                Button(T("detail.close"), action: close).buttonStyle(QuietButtonStyle())
            }
        }
    }

    private var earlier: some View {
        TextSection(title: T("detail.earlier")) {
            VStack(spacing: 0) {
                ForEach(others) { item in
                    NavigationLink { CheckDetailView(check: item, onCheck: onCheck) } label: {
                        VStack(spacing: 0) {
                            Hairline()
                            HStack(alignment: .top, spacing: 14) {
                                CheckThumb(check: item, size: 56)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(Dates.medium(item.date)).font(AppFont.small).foregroundStyle(Palette.muted)
                                    DotLine(level: item.urgency, text: item.urgency.short, font: AppFont.text(.subheadline, .semibold))
                                    Text(item.headline).font(AppFont.small).foregroundStyle(Palette.ink)
                                }
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                    }
                    .buttonStyle(.plain)
                }
                Hairline()
            }
        }
    }

    private var note: some View {
        TextSection(title: T("detail.note")) {
            TextField(T("detail.note.placeholder"), text: $check.note, axis: .vertical)
                .font(AppFont.body)
                .lineLimit(2...10)
                .padding(14)
                .background(Palette.field, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func markVet() {
        guard CheckActions.finish(check, closes: false, context: context) else { return }
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func close() {
        guard CheckActions.finish(check, closes: true, context: context) else { return }
        Haptics.success()
    }

    /// Ohne Nachfrage: „Rückgängig machen“ holt den Check mit Foto und Notiz zurück.
    private func delete() {
        guard !isGone else { return }
        isGone = true
        dismiss()
        let doomed = check
        let modelContext = context
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            CheckActions.delete(doomed, context: modelContext)
        }
    }
}

/// Eine Stelle auf dem heutigen Foto des Tiers neu zeigen.
private struct SpotPicker: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let pet: Pet
    let check: HealthCheck
    @State private var point: PhotoPoint?
    @State private var notSaved = false

    var body: some View {
        GeometryReader { geo in
            if let look = PetLook(pet) {
                let box = CGRect(x: 24, y: 64, width: geo.size.width - 48, height: max(geo.size.height - 130, 100))
                let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
                ZStack(alignment: .topLeading) {
                    PetPhoto(look: look, stage: stage) {
                        Haptics.tick()
                        point = $0
                    }
                    if let point { SpotRing(color: Palette.action, diameter: 32, width: 4).position(stage.place(point)) }
                    Text(T("setup.what.point")).font(AppFont.strong).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 12)
                        .allowsHitTesting(false)
                }
            }
        }
        .background(Palette.page.ignoresSafeArea())
        .overlay(alignment: .topLeading) {
            RoundButton(symbol: "xmark", label: T("common.cancel")) { dismiss() }.padding(.leading, 24).padding(.top, 16)
        }
        .bottomAction {
            Button(T("common.save")) {
                if let point { check.photoSpot = pet.spot(at: point) }
                if context.keep(tells: false) { dismiss() } else { notSaved = true }
            }
            .buttonStyle(.primary)
            .disabled(point == nil)
        }
        .saveAlert($notSaved)
    }
}
