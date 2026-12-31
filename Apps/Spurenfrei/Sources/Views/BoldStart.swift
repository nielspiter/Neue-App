import PhotoCore
import SwiftUI

// Neue Gestaltung (`LookVariant.bold`): Startseite mit den gesuchten Lebensmitteln um den Kamera-Knopf und ein Ergebnis,
// das die gefundenen Lebensmittel zeigt. Ohne Leinen, Papier und Zackenrand.

/// Neutrale Farben der neuen Gestaltung. Die Farben der Urteile kommen weiter aus `Palette`.
enum BoldLook {
    static let groundUI = PaletteValues.dynamic(0xFFFFFF, 0x101417)
    static let ground = Color(uiColor: groundUI)
    static let inkUI = PaletteValues.dynamic(0x14191D, 0xEEF2F4)
    static let ink = Color(uiColor: inkUI)
    static let mutedUI = PaletteValues.dynamic(0x505A62, 0xAFB9C0)
    static let muted = Color(uiColor: mutedUI)
    static let fillUI = PaletteValues.dynamic(0xF1F4F6, 0x20272C)
    static let fill = Color(uiColor: fillUI)
    static let line = Color(uiColor: PaletteValues.dynamic(0xD5DCE0, 0x3A444B))
    static let ring = Color(uiColor: PaletteValues.dynamic(0xDCE9EC, 0x1F3A41))
    static let chosen = Color(uiColor: PaletteValues.dynamic(0x14191D, 0xEEF2F4))
    static let onChosen = Color(uiColor: PaletteValues.dynamic(0xFFFFFF, 0x14191D))
    static let foodBack = Color(uiColor: PaletteValues.dynamic(0xE4EAED, 0x3B464D))
}

/// Bild eines Lebensmittels, sonst eine neutrale Scheibe. Rein schmückend: Der Name steht immer daneben.
struct FoodPicture: View {
    @Environment(\.colorScheme) private var scheme
    let image: String?
    let size: CGFloat

    var body: some View {
        Group {
            if let image {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .background { if scheme == .dark { Circle().fill(BoldLook.foodBack).padding(-2) } }
            } else {
                Circle()
                    .fill(BoldLook.foodBack)
                    .overlay {
                        Image(systemName: "fork.knife")
                            .font(.system(size: size * 0.34, weight: .medium))
                            .foregroundStyle(BoldLook.muted)
                    }
                    .padding(size * 0.06)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(scheme == .dark ? 0 : 0.18), radius: 5, y: 4)
        .accessibilityHidden(true)
    }
}

/// Personenwahl ohne Papier: gewählt ist dunkel gefüllt.
struct BoldPersonPicker: View {
    @Environment(\.theme) private var theme
    let people: [Person]
    @Binding var activeID: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            capsule
            ScrollView(.horizontal, showsIndicators: false) { capsule }
        }
    }

    private var capsule: some View {
        HStack(spacing: 2) {
            ForEach(people) { person in choice(person) }
        }
        .padding(3)
        .background(Capsule().fill(BoldLook.fill))
    }

    private func choice(_ person: Person) -> some View {
        let isChosen: Bool = person.id == Household.active(people, id: activeID).id
        return Button {
            Haptics.tick()
            activeID = person.id
        } label: {
            HStack(spacing: 6) {
                FaceView(isMe: person.isMe, size: 28)
                Text(person.name)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .lineLimit(1)
            }
            .padding(.leading, 5)
            .padding(.trailing, 14)
            .frame(minHeight: 38)
            .foregroundStyle(isChosen ? BoldLook.onChosen : BoldLook.ink)
            .background(Capsule().fill(isChosen ? BoldLook.chosen : Color.clear))
            .tapArea(3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("person.for", person.name))
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

/// Startseite „Prüfen“ in der neuen Gestaltung.
struct BoldStart: View {
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 38
    @ScaledMetric(relativeTo: .largeTitle) private var smallTitleSize: CGFloat = 27
    let people: [Person]
    let person: Person
    @Binding var activeID: String
    let recent: Check?
    /// Verbleibende Gratis-Prüfungen; `nil` mit Abo.
    let freeLeft: Int?
    let onScan: (CheckKind) -> Void
    let onShowProfile: () -> Void
    let onShowCard: () -> Void

    var body: some View {
        GeometryReader { geo in
            let compact: Bool = geo.size.width < 380 || geo.size.height < 660
            ScrollView {
                VStack(alignment: .leading, spacing: compact ? 12 : 18) {
                    header
                    title(compact)
                    field(width: geo.size.width, compact: compact)
                    if person.profile.isEmpty { chooseButton }
                    rows(compact)
                    if let recent { recentCard(recent, compact: compact) }
                }
                .padding(.top, compact ? 2 : 6)
                .padding(.bottom, 16)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            BoldPersonPicker(people: people, activeID: $activeID)
            Button(action: onShowProfile) {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(BoldLook.ink)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().strokeBorder(BoldLook.muted, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.person.add"))
            .fixedSize()
            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppLayout.edge)
    }

    /// „Sind deine Allergene drin?“ bzw. mit dem Namen der gewählten Person.
    static func question(for person: Person) -> String {
        person.isMe ? T("home.ask.me") : T("home.ask.for", person.name)
    }

    private func title(_ compact: Bool) -> some View {
        Text(BoldStart.question(for: person))
            .font(.system(size: compact ? smallTitleSize : titleSize, weight: .bold))
            .kerning(-0.8)
            .foregroundStyle(BoldLook.ink)
            .lineLimit(compact ? 1 : 2)
            .minimumScaleFactor(0.65)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppLayout.edge)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Lebensmittel und Kamera

    private func field(width: CGFloat, compact: Bool) -> some View {
        let parts = FoodItem.onStart(FoodItem.all(person.profile))
        let plan = StartField(width: width, isCompact: compact, count: parts.shown.count)
        return ZStack {
            ForEach(Array(parts.shown.enumerated()), id: \.element.id) { index, item in
                food(item, at: index, plan: plan)
            }
            if parts.more > 0 { moreButton(parts.more, plan: plan) }
            camera(plan).position(plan.center)
        }
        .frame(width: width, height: plan.height)
    }

    /// Ein Tipp auf ein Lebensmittel oder seinen Namen öffnet das Profil, wo man es ändert.
    private func food(_ item: FoodItem, at index: Int, plan: StartField) -> some View {
        let label: CGRect = plan.labelBox(index)
        let picture: CGPoint = plan.foodCenter(index)
        return Group {
            Button(action: onShowProfile) {
                FoodPicture(image: item.image, size: plan.foodSize).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
            .position(picture)
            Button(action: onShowProfile) {
                Text(item.name)
                    .font(theme.font(plan.isCompact ? .subheadline : .body, weight: .semibold))
                    .foregroundStyle(Palette.petrol)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: label.width, height: label.height)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("home.food.hint"))
            .position(x: label.midX, y: label.midY)
        }
    }

    private func moreButton(_ count: Int, plan: StartField) -> some View {
        Button(action: onShowProfile) {
            Text(verbatim: "+\(count)")
                .font(theme.font(.subheadline, weight: .bold))
                .foregroundStyle(Palette.petrol)
                .padding(.horizontal, 12)
                .frame(minWidth: 44, minHeight: 28)
                .background(Capsule().fill(BoldLook.fill))
                .tapArea(8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(BoldStart.moreNames(person.profile))
        .accessibilityHint(T("home.food.hint"))
        .position(plan.moreCenter)
    }

    /// VoiceOver nennt alle Namen hinter „+n“.
    static func moreNames(_ profile: AllergyProfile) -> String {
        let names: [String] = FoodItem.all(profile).dropFirst(FoodItem.maxOnStart).map(\.name)
        return names.joined(separator: ", ")
    }

    private func camera(_ plan: StartField) -> some View {
        Button {
            Haptics.tap()
            onScan(.label)
        } label: {
            VStack(spacing: plan.isCompact ? 4 : 8) {
                Image(systemName: "camera")
                    .font(.system(size: plan.isCompact ? 27 : 36, weight: .medium))
                    .accessibilityHidden(true)
                Text(T("home.scan.label"))
                    .font(.system(size: plan.isCompact ? 17 : 20, weight: .bold))
                    .lineLimit(3)
                    .minimumScaleFactor(0.7)
                if let freeLeft {
                    Text(T("home.free", freeLeft))
                        .font(.system(size: plan.isCompact ? 13 : 15, weight: .medium))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(Color(uiColor: AppRecipe.onButtonUI))
            .padding(.horizontal, plan.radius * 0.16)
            .padding(.vertical, plan.radius * 0.2)
            .frame(width: plan.radius * 2, height: plan.radius * 2)
            .background(Circle().fill(Color(uiColor: AppRecipe.buttonPetrolUI)))
            .padding(plan.ring - plan.radius)
            .background(Circle().fill(BoldLook.ring))
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("start.scan")
    }

    /// Ohne Allergene gibt es nichts zu suchen: Das steht als Knopf unter der Kamera.
    private var chooseButton: some View {
        Button(action: onShowProfile) {
            Label(T("home.sentence.choose"), systemImage: "plus.circle")
                .font(theme.font(.body, weight: .semibold))
                .foregroundStyle(Palette.petrol)
                .frame(maxWidth: .infinity, minHeight: 50)
                .overlay(Capsule().strokeBorder(Palette.petrol, lineWidth: 1.5))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, AppLayout.edge)
    }

    // MARK: Weitere Wege

    private func rows(_ compact: Bool) -> some View {
        VStack(spacing: compact ? 10 : 12) {
            HStack(spacing: 10) {
                way(.menu, compact: compact) { onScan(.menu) }
                way(.dish, compact: compact) { onScan(.dish) }
            }
            .fixedSize(horizontal: false, vertical: true)
            cardRow(compact)
        }
        .padding(.horizontal, AppLayout.edge)
    }

    private func way(_ row: ShieldView.StartRow, compact: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: row.symbol).accessibilityHidden(true)
                Text(row.title).lineLimit(2).minimumScaleFactor(0.8)
            }
            .font(theme.font(compact ? .subheadline : .body, weight: .semibold))
            .foregroundStyle(BoldLook.ink)
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: compact ? 46 : 52, maxHeight: .infinity)
            .background(Capsule().fill(BoldLook.fill))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func cardRow(_ compact: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)
        return Button {
            Haptics.tap()
            onShowCard()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: ShieldView.StartRow.card.symbol)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Palette.petrol)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text(ShieldView.StartRow.card.title)
                        .font(theme.font(.body, weight: .semibold))
                        .foregroundStyle(BoldLook.ink)
                    if let detail = ShieldView.StartRow.card.detail(severity: person.profile.severity) {
                        Text(detail).font(theme.font(.subheadline)).foregroundStyle(BoldLook.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(BoldLook.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, compact ? 4 : 8)
            .frame(maxWidth: .infinity, minHeight: compact ? 50 : 60, alignment: .leading)
            .background(shape.fill(BoldLook.fill))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    // MARK: Zuletzt geprüft

    /// Kleines iPhone: Urteil und Trefferzahl in einer Zeile statt je Stufe eine; alle Namen stehen einen Tipp weiter im Bericht.
    /// Ohne Treffer `nil`, dann gilt der volle Satz („Kein Treffer – keine Garantie“, unklar oder fehlende Auswahl).
    static func shortLine(_ verdict: Verdict) -> CheckRow.StageLine? {
        guard !verdict.hits.isEmpty else { return nil }
        let count: Int = verdict.hits.count
        let hits: String = count == 1 ? T("bon.hits.one") : T("bon.hits.many", count)
        return CheckRow.StageLine(symbol: CrossCheck.symbol(for: verdict), text: CrossCheck.status(for: verdict) + " · " + hits,
                                  color: VerdictTone.of(verdict).headline, weight: .bold)
    }

    /// Bei „Kein Treffer – keine Garantie“ steht der Satz schon in der Zeile, sonst folgt er darunter. Er fehlt nie.
    static func showsGuarantee(_ verdict: Verdict?) -> Bool { verdict?.level != .nothingFound }

    /// Letztes Produkt mit allen Stufen; „Keine Garantie“ gehört fest zur selben Karte.
    private func recentCard(_ check: Check, compact: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        let verdict: Verdict? = check.analysis.map { AllergenCheck.verdict(for: $0, profile: person.profile) }
        let full: [CheckRow.StageLine] = verdict.map { CheckRow.stageLines($0, theme: theme) } ?? []
        let short: CheckRow.StageLine? = compact ? verdict.flatMap { BoldStart.shortLine($0) } : nil
        let lines: [CheckRow.StageLine] = short.map { [$0] } ?? full
        let parts: [String?] = [T("home.recent"), CheckRow.kindName(check.kind), CheckDate.day(check.date)]
        let meta: String = parts.compactMap { $0 }.joined(separator: " · ")
        return NavigationLink {
            CheckDetailView(check: check, onScan: { onScan(.label) })
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(meta)
                        .font(theme.font(.footnote))
                        .foregroundStyle(BoldLook.muted)
                    Text(check.displayName)
                        .font(theme.font(.headline, weight: .bold))
                        .foregroundStyle(BoldLook.ink)
                        .lineLimit(compact ? 1 : nil)
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Image(systemName: line.symbol)
                                .font(.system(size: CheckRow.stageSymbolSize, weight: .bold))
                                .accessibilityHidden(true)
                            Text(line.text).font(theme.font(.subheadline, weight: .semibold))
                        }
                        .foregroundStyle(line.color)
                    }
                    if BoldStart.showsGuarantee(verdict) {
                        Text(ListGuaranteeNote.text)
                            .font(theme.font(compact ? .footnote : .subheadline, weight: .semibold))
                            .foregroundStyle(BoldLook.ink)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(BoldLook.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .overlay(shape.strokeBorder(BoldLook.line, lineWidth: 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .padding(.horizontal, AppLayout.edge)
    }
}

/// Teller mit den gefundenen Lebensmitteln. Bis vier Treffer rund (wenn er passt), sonst im Raster; alle mit Namen und Stufe.
struct FoodPlate: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict

    static let circleSize: CGFloat = 350

    var body: some View {
        if verdict.hits.count <= ResultPlate.maxInCircle {
            ViewThatFits(in: .horizontal) {
                circle
                grid
            }
            .frame(maxWidth: .infinity)
        } else {
            grid
        }
    }

    private var tone: VerdictTone { VerdictTone.of(verdict) }

    private var circle: some View {
        let hits: [Hit] = verdict.hits
        let top: [Hit] = Array(hits.prefix(2))
        let bottom: [Hit] = Array(hits.dropFirst(2))
        let isSingleRow: Bool = bottom.isEmpty
        let size: CGFloat = isSingleRow ? 290 : FoodPlate.circleSize
        return VStack(spacing: 14) {
            HStack(alignment: .top, spacing: 6) {
                ForEach(top) { hit in item(hit, picture: 84, width: isSingleRow ? 122 : 124) }
            }
            if !isSingleRow {
                HStack(alignment: .top, spacing: 6) {
                    ForEach(bottom) { hit in item(hit, picture: 56, width: 112) }
                }
            }
        }
        .frame(width: size, height: size)
        .background(Circle().fill(tone.tint))
        .overlay(Circle().strokeBorder(tone.headline, lineWidth: 4))
    }

    private var grid: some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        let columns: [GridItem] = [GridItem(.adaptive(minimum: 74), spacing: 2, alignment: .top)]
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(verdict.hits) { hit in item(hit, picture: 58, width: nil) }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(shape.fill(tone.tint))
        .overlay(shape.strokeBorder(tone.headline, lineWidth: 3))
    }

    private func item(_ hit: Hit, picture: CGFloat, width: CGFloat?) -> some View {
        let food: FoodItem = FoodItem.of(hit)
        let color: Color = hit.status.ink(tracesMatter: verdict.tracesMatter)
        let word: String = CheckReport.statusWord(hit.status, tracesMatter: verdict.tracesMatter)
        return VStack(spacing: 2) {
            FoodPicture(image: food.image, size: picture)
            Text(food.name)
                .font(theme.font(.subheadline, weight: .bold))
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .multilineTextAlignment(.center)
            HStack(spacing: 4) {
                Image(systemName: hit.status.symbol)
                    .font(.system(size: 11, weight: .bold))
                    .accessibilityHidden(true)
                Text(word)
                    .font(theme.font(.footnote, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .foregroundStyle(color)
        .frame(width: width)
        .accessibilityElement(children: .combine)
    }
}

/// Fläche ohne Lebensmittel: Fragezeichen bei „unklar“, der Rat zum Etikett bei „Kein Treffer“.
struct MessagePlate<Content: View>: View {
    let tint: Color
    let line: Color
    let symbol: String
    @ViewBuilder var content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(line)
                .frame(minWidth: 44)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .background(shape.fill(tint))
        .overlay(shape.strokeBorder(line, lineWidth: 3))
    }
}
