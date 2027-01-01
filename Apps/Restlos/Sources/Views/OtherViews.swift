import SwiftUI
import SwiftData
import UserNotifications
import UniformTypeIdentifiers
import PhotoCore

/// Gerettet, Lauf 5 „Küchentisch“ (D29, Übernahme 1/2, Verbesserung 7): Monat als Oberzeile, Titel New York, grüner
/// Block mit großer Zahl (New York fett, Grün), „≈ 41 € nicht weggeworfen · Schätzung“ in einer Zeile, Balken „23 von 30“
/// und „Noch 7 bis zu deinem Monatsziel“; rechts das Glas mit Füllstand. Darunter die Abzeichen als Medaillen (Lauf 14,
/// N2: vor der Woche), dann die Woche mit Serie. Weggeworfenes steht klein ganz unten.
/// Lauf 20 „Zeitleiste“ (E-4): Monat als Oberzeile, Titel „Gerettet“, rechts das Profil. Darunter ein Ring „23 von 30“
/// mit „23 Lebensmittel rechtzeitig verbraucht“, der Monatskalender (`LazyVGrid`, 7 Spalten, Kreise 44 pt, die Zahl im
/// grünen Kreis = an dem Tag gerettet, heute umrandet) mit Legende, dann Serie und nächstes Abzeichen als Liste und
/// „Alle Abzeichen (2 von 7)“ zum Aufklappen. Glas, Balken und Wochenreihe entfallen (der Kalender zeigt dasselbe).
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \SavedRecipe.savedAt) private var recipes: [SavedRecipe]
    @Query private var allPantry: [PantryItem]
    @Environment(\.modelContext) private var context
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onScan: () -> Void
    var onOpenProfile: () -> Void = {}
    /// Lauf 20: Abzeichen-Reihe zugeklappt; „Nächstes Abzeichen“ steht immer sichtbar in der Liste.
    /// Lauf 25 (AJ2): aufgeklappt (`ProgressLayout.badgesOpenByDefault`): Unter der Liste lag y 570–810 leer; die
    /// Medaillen füllen die Fläche mit Inhalt und enden über Verlauf und Menüleiste. Zuklappen geht weiter.
    @State private var showBadges = ProgressLayout.badgesOpenByDefault

    init(onScan: @escaping () -> Void, onOpenProfile: @escaping () -> Void = {}) {
        self.onScan = onScan
        self.onOpenProfile = onOpenProfile
    }

    private var pantry: [PantryItem] { FirstRescue.isShot() ? allPantry.filter { $0.usedAt == nil } : allPantry }
    private var balance: Pantry.Balance { Pantry.balance(pantry) }
    private var cooked: [SavedRecipe] { FirstRescue.isShot() ? [] : recipes.filter { $0.cookedAt != nil } }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }
    private var monthItems: [PantryItem] { RescueGoal.monthItems(pantry) }
    /// FM3: nur gelesen, damit die Seite nach einer Änderung im Profil neu rechnet.
    @AppStorage(RestlosKeys.weeklyGoal) private var storedGoal = 0
    private var goal: Int {
        RescueGoal.monthlyGoal(weekly: storedGoal > 0 ? storedGoal : Achievements.weeklyGoal)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ProgressLayout.spacing) {
                    KitchenHeader(overline: Date.now.formatted(.appDateTime.month(.wide).locale(TextLanguage.dates)), title: T("tab.progress")) {
                        profileButton
                    }
                    .padding(.bottom, 4)
                    // Lauf 10 (K11): „Beispieldaten“ dezent oben statt unter der Menüleiste.
                    SampleDataNote()
                    if isBold && Pantry.rescuedTotal(pantry) == 0 {
                        firstRescue
                    } else {
                        ringCard
                        if Pantry.rescuedTotal(pantry) == 0 {
                            Text(T("progress.rescued.empty")).font(.subheadline).foregroundStyle(Kitchen.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        // Lauf 21 (AC9, AC10): Kalender mit Datum und kleiner Zahl daneben (ohne Legende), darunter die Liste
                        // mit Serie und nächstem Abzeichen; die zweite Zeile klappt alle Abzeichen auf (vorher eigene Zeile
                        // „Alle Abzeichen“). Alles endet in Ruhelage über Verlauf und Menüleiste (`ProgressLayout`).
                        calendarCard
                        listCard
                        if showBadges {
                            badgeSection
                        }
                    }
                    // Lauf 23 (AF7): Das Kleingedruckte unten entfällt („Insgesamt 4 gerettet“ und „Etwa 6 € geschätzt“
                    // wiederholten die Ring-Karte, davor 60 pt Lücke). Was neu ist, steht in der Karte (`ringNotes`).
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.top, 8)
                // Lauf 7 (E11), Lauf 8 (G5): Inhalt endet mindestens Leistenhöhe + 16 über dem unteren Rand. Lauf 12 (M1):
                // Leiste (safeArea) + Streifen (`kitchenBarEdge`, am ScrollView) + `endPadding`; der Streifen deckt auch
                // im ungescrollten Bild alles unter der Leiste ab.
                .padding(.bottom, Kitchen.endPadding)
            }
            .kitchenBarEdge()
            .rescueUndoBar(isBold)
            .background(Kitchen.background.ignoresSafeArea())
            .navigationTitle(T("tab.progress"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Noch nichts gerettet (neue Gestaltung)

    @ViewBuilder
    private var firstRescue: some View {
        FirstRescueCard(items: FirstRescue.items(pantry), goal: goal, onEaten: { markEaten($0) }, onScan: onScan)
        ForEach(ProgressNotes.lines(month: 0, total: 0, wasted: balance.wastedCount), id: \.self) { line in
            Text(line)
                .font(.footnote)
                .foregroundStyle(Kitchen.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        badgeSection
    }

    /// Wie „Verbraucht“ auf dem Start, mit „Rückgängig“ über der Menüleiste.
    private func markEaten(_ item: PantryItem) {
        let context: ModelContext = self.context
        let before: Int = monthItems.count
        withAnimation(.easeInOut(duration: 0.25)) { item.usedAt = .now }
        guard context.keep() else { return }
        Haptics.success()
        UndoCenter.shared.propose(T("undo.used", item.name), rescue: RescueStep(before: before, added: 1, goal: goal)) {
            withAnimation(.easeInOut(duration: 0.25)) { item.usedAt = nil }
            guard context.keep() else { return false }
            Task { await PantryReminder.refresh(context: context) }
            return true
        }
        Achievements.evaluate(context: context, badges: badges)
        Task { await PantryReminder.refresh(context: context) }
    }

    // MARK: Gerettet-Block

    /// Lauf 20 (E-4): Profil oben rechts (vorher auf dem Start). Lauf 23 (AF8): derselbe Knopf auch auf dem Start.
    private var profileButton: some View {
        ProfileButton(action: onOpenProfile)
    }

    /// Lauf 20 (E-4): Ring „23 von 30“ (Grün auf hellem Grün, Zahl gerundet fett) und rechts „23 Lebensmittel rechtzeitig
    /// verbraucht“, der geschätzte Wert und wie viel bis zum Monatsziel fehlt. Ersetzt den grünen Block mit Balken.
    private var ringCard: some View {
        let count: Int = monthItems.count
        let value: Double = Pantry.balance(monthItems).usedValue
        let fraction: Double = RescueGoal.fraction(count: count, goal: goal)
        return HStack(alignment: .center, spacing: 18) {
            ZStack {
                Circle()
                    .stroke(Kitchen.savedFill, lineWidth: ProgressLayout.ringWidth)
                Circle()
                    .trim(from: 0, to: CGFloat(fraction))
                    .stroke(Kitchen.saved, style: StrokeStyle(lineWidth: ProgressLayout.ringWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(count)")
                        .font(.system(.largeTitle, design: Kitchen.titleDesign, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(Kitchen.saved)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    // Lauf 23 (AF6): „Ziel 30“ statt „von 30“ (ohne Bezug); die Einheit nennt der Satz daneben
                    // („4 Lebensmittel rechtzeitig verbraucht“), den Monat die Oberzeile.
                    Text(T("progress.ring.of", goal))
                        .font(.caption)
                        .foregroundStyle(Kitchen.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(ProgressLayout.ringWidth + 4)
            }
            .frame(width: ProgressLayout.ring, height: ProgressLayout.ring)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(count == 1 ? T("progress.ring.title.one") : T("progress.ring.title", count))
                    .font(.headline)
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if value > 0 {
                    // Lauf 7 (E5): bis zu zwei Zeilen statt „· Schätzu…“ abgeschnitten.
                    Text(T("progress.month.value", LocalMoney.local(value)))
                        .font(.subheadline)
                        .foregroundStyle(Kitchen.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Lauf 22 (AD2): Die Zeile „Noch 26 bis zu deinem Monatsziel“ entfällt: Der Ring „4 von 30“ sagt dasselbe.
                // Lauf 23 (AF7): Weggeworfenes (und eine abweichende Gesamtzahl) klein in der Karte statt unten allein.
                ForEach(ProgressNotes.lines(month: count, total: Pantry.rescuedTotal(pantry),
                                            wasted: balance.wastedCount), id: \.self) { line in
                    Text(line)
                        .font(.footnote)
                        .foregroundStyle(Kitchen.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kitchenCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("progress.of", count, goal) + ". " + (count == 1 ? T("progress.ring.title.one") : T("progress.ring.title", count)))
    }

    // MARK: Monatskalender (Lauf 20)

    /// Lauf 20 (Bau-Hinweis 5): Monat als `LazyVGrid` mit 7 Spalten, Kreise 44 pt. Grün gefüllt mit der Zahl = an dem Tag
    /// gerettet (die Zahl steht immer im Kreis, nicht nur die Farbe), heute mit Ring in Tinte, sonst der Tag in Text 2.
    /// Ersetzt die Wochenreihe (Lauf 10), die Kennzahlen stehen in der Liste darunter.
    private var calendarCard: some View {
        // Lauf 22 (AD4): nur die laufende Woche (eine Reihe) statt des ganzen Monats; die Monatssumme steht im Ring.
        // Lauf 24 (AI9): immer sieben Tage mit Datum, auch über die Monatsgrenze (vorher Fr/Sa/So leer, wenn der Monat am
        // Donnerstag endete: „1. bis 3. Jan.“ fehlten, die Leiste wirkte kaputt). Tage aus dem anderen Monat grau.
        // Lauf 25 (AJ1): Wochentage und Tage in EINER Liste mit eindeutigen Kennungen (`RescueGoal.calendarCells`).
        // Vorher zwei `ForEach` mit Positions-Kennung im selben Lazy-Raster (Kennungen 0…6 doppelt): Die Tage wurden
        // nicht gezeichnet, nur Wochentage und Legende standen da.
        let cells: [CalendarCell] = RescueGoal.calendarCells(pantry)
        return VStack(alignment: .leading, spacing: 8) {
            LazyVGrid(columns: ProgressLayout.calendarColumns, spacing: ProgressLayout.calendarRowSpacing) {
                ForEach(cells) { cell in
                    switch cell {
                    case .letter(_, let text):
                        Text(text)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Kitchen.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .accessibilityHidden(true)
                    case .day(_, let day, let count, let isToday, let inMonth):
                        calendarDay(day, count: count, isToday: isToday, inMonth: inMonth)
                    }
                }
            }
            // Lauf 24 (AI8): Was die kleine grüne Zahl heißt, steht einmal darunter (vorher mehrdeutig: Lebensmittel
            // oder Gerichte?). Nur, wenn in der Woche etwas gerettet wurde.
            if cells.contains(where: { $0.count > 0 }) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Kitchen.saved)
                        .frame(width: ProgressLayout.legendDot, height: ProgressLayout.legendDot)
                        .accessibilityHidden(true)
                    Text(T("progress.week.legend"))
                        .font(.caption)
                        .foregroundStyle(Kitchen.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 8)
            }
        }
        .padding(.horizontal, ProgressLayout.calendarInset)
        .padding(.vertical, ProgressLayout.calendarPadding)
        .frame(maxWidth: .infinity)
        .kitchenCard()
    }

    /// Lauf 21 (AC9): Das Datum bleibt immer stehen. Ein Tag mit Gerettetem hat eine hellgrüne Fläche und oben rechts
    /// eine kleine grüne Zahl (wie viel an dem Tag gerettet); heute mit Ring in Tinte. Vorher ersetzte die Zahl das Datum
    /// („2“ am 28. und 29.), und eine Legende musste es erklären; die entfällt.
    /// Lauf 24 (AI9): `inMonth: false` (Tag aus dem Vor- oder Folgemonat in derselben Woche) in Text 3. (AI8): Ohne
    /// Erklärung blieb die kleine Zahl mehrdeutig; eine Zeile Legende steht jetzt einmal unter der Woche.
    private func calendarDay(_ day: Int, count: Int, isToday: Bool, inMonth: Bool) -> some View {
        let size: CGFloat = ProgressLayout.calendarCircle
        let plain: Color = inMonth ? Kitchen.secondary : Kitchen.tertiary
        return Text(String(day))
            .font(isToday || count > 0 ? Font.body.weight(.semibold) : Font.body)
            .monospacedDigit()
            .foregroundStyle(count > 0 ? Kitchen.savedText : (isToday ? Kitchen.ink : plain))
            .lineLimit(1)
            .frame(width: size, height: size)
            .background {
                if count > 0 { Circle().fill(Kitchen.savedFill) }
            }
            .overlay {
                if isToday { Circle().strokeBorder(Kitchen.ink, lineWidth: 2) }
            }
            .overlay(alignment: .topTrailing) {
                if count > 0 {
                    Text(String(count))
                        .font(.caption2.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(Kitchen.onSaved)
                        .padding(.horizontal, 4)
                        .frame(minWidth: ProgressLayout.calendarBadge, minHeight: ProgressLayout.calendarBadge)
                        .background(Kitchen.saved, in: Capsule())
                        .offset(x: ProgressLayout.calendarBadgeOffset, y: -ProgressLayout.calendarBadgeOffset)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(count > 0 ? T("progress.calendar.cell", day, count) : String(day))
            .accessibilityAddTraits(isToday ? .isSelected : [])
    }

    // MARK: Serie und nächstes Abzeichen (Lauf 20)

    /// Laufende Serie in Tagen (nicht die beste).
    private var streak: Int { Streaks.compute(dates: cooked.compactMap(\.cookedAt)).current }

    /// Lauf 20 (E-4): Liste mit zwei Zeilen: Serie („5 Tage in Folge“, darunter „Diese Woche 2 von 3 Reste-Gerichten“)
    /// und das nächste Abzeichen mit Stand.
    private var listCard: some View {
        let next: BadgeProgress.Step? = BadgeProgress.next(order: badges.all.map(\.id), unlocked: Set(badges.unlocked.keys),
                                                           counts: badgeCounts)
        // Lauf 25 (AJ2): ein Zielbegriff auf der Seite (der Ring „Ziel 30“). Das Wochenziel-Abzeichen heißt in der Zeile
        // nach dem, was zu tun ist („3 Reste-Gerichte in einer Woche“), mit Stand darunter (`MedalNote.listTitle`).
        let nextTitle: String? = next.flatMap { step in
            badges.all.first { $0.id == step.id }.map { MedalNote.listTitle(step, title: $0.title) }
        }
        let allText: String = T("progress.badges.all", badges.unlocked.count, badges.all.count)
        return VStack(spacing: 0) {
            // Lauf 24 (AI8): ein Ziel sichtbar (der Ring „Ziel 30“). Die Unterzeile „Diese Woche 2 von 3 Reste-Gerichten“
            // war ein zweites Ziel mit anderer Einheit direkt unter dem Ring; sie entfällt.
            listRow(symbol: ProgressLayout.streakSymbol,
                    title: "\(streak) " + (streak == 1 ? T("progress.week.metric.streak.one") : T("progress.week.metric.streak")),
                    sub: nil)
            Rectangle().fill(Kitchen.line).frame(height: 1).padding(.leading, 72)
            // Lauf 21 (AC10): Die Zeile „Nächstes Abzeichen“ klappt alle Abzeichen auf (Pfeil rechts); ohne nächstes
            // Abzeichen steht dort „Alle Abzeichen (7 von 7)“. Vorher eine eigene Zeile darunter, die halb unter der Leiste lag.
            Button {
                Haptics.tap()
                withAnimation(.easeInOut(duration: 0.25)) { showBadges.toggle() }
            } label: {
                listRow(symbol: "lock",
                        title: nextTitle ?? allText,
                        sub: next.flatMap { MedalNote.listSub($0) },
                        chevron: showBadges ? "chevron.up" : "chevron.down")
            }
            .buttonStyle(.plain)
            .accessibilityHint(allText)
            .accessibilityAddTraits(showBadges ? .isSelected : [])
        }
        .kitchenCard()
    }

    /// Lauf 21 (AC10): Innenabstand 8 statt 12 pt (Zeile 60 statt 68 pt, `ProgressLayout.listRowHeight`).
    private func listRow(symbol: String, title: String, sub: String?, chevron: String? = nil) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(symbol == ProgressLayout.streakSymbol ? Kitchen.saved : Kitchen.ink)
                .frame(width: ProgressLayout.listIcon, height: ProgressLayout.listIcon)
                .background(Kitchen.pictureGround, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let sub {
                    Text(sub)
                        .font(.subheadline)
                        .foregroundStyle(Kitchen.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            if let chevron {
                Image(systemName: chevron)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Kitchen.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, ProgressLayout.listRowPadding)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // Lauf 21 (Aufräumen): `weekLine` (Satz der alten Wochenkarte) und `badgeToggle` (eigene Zeile) entfallen.

    // MARK: Abzeichen

    /// Medaillen: Kreis mit Zeichnung; erreichte farbig, gesperrte mit Bild 40 % und Schloss, Name im selben Ton
    /// (Verbesserung 4). Darunter Datum oder Stand („2 von 5“). Erreichte zuerst, dann die nächsten.
    private var badgeSection: some View {
        let order: [Badge] = BadgeArt.ordered(badges.all, unlocked: Set(badges.unlocked.keys), counts: badgeCounts)
        return VStack(alignment: .leading, spacing: 12) {
            // Lauf 18 (V8): Zähler „2 von 7“ direkt neben der Überschrift statt am rechten Rand (wirkte dort bündig mit der
            // Bildschirmkante, über der angeschnittenen Medaillenreihe).
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("progress.badges")).font(.subheadline.weight(.semibold)).foregroundStyle(Kitchen.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("progress.of", badges.unlocked.count, badges.all.count)).font(.footnote).foregroundStyle(Kitchen.secondary)
                Spacer(minLength: 0)
            }
            // Lauf 12 (M1): bewusster Anschnitt: auf dem iPhone 3½ Medaillen breit (`MedalLayout`), die halbe vierte zeigt,
            // dass es zur Seite weitergeht (vorher 4 Medaillen mit zufällig angeschnittenem Namen „5 Gerichte“).
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: MedalLayout.spacing) {
                    ForEach(order) { badge in
                        medal(badge)
                    }
                }
                .padding(.horizontal, Kitchen.edge)
                .padding(.vertical, 4)
            }
            .padding(.horizontal, -Kitchen.edge)
            // Lauf 15 (P7): kürzerer Auslauf (24 statt 36 pt): Die halbe vierte Medaille bleibt als Medaille erkennbar,
            // statt dass nur ein verirrtes Zeichen ihres Stands („5“) sichtbar ist.
            .trailingFade(width: MedalLayout.fadeWidth)
        }
    }

    private func medal(_ badge: Badge) -> some View {
        let on = badges.isUnlocked(badge.id)
        let sub: String = medalNote(badge, on: on)
        return VStack(spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                Circle()
                    .fill(on ? BadgeArt.tint(badge.id) : Kitchen.neutralFill)
                    .overlay { Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 4) }
                    .overlay {
                        Image(BadgeArt.food(badge.id).warmAssetName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: MedalLayout.art, height: MedalLayout.art)
                            .opacity(on ? 1 : 0.4)
                    }
                    .frame(width: MedalLayout.circle, height: MedalLayout.circle)
                    .shadow(color: .black.opacity(on ? 0.08 : 0), radius: 5, x: 0, y: 3)
                if !on {
                    Image(systemName: "lock")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Kitchen.secondary)
                        .frame(width: 24, height: 24)
                        .background(Kitchen.surface, in: Circle())
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                        .offset(x: 2, y: 2)
                }
            }
            .accessibilityHidden(true)
            // Lauf 12 (M1): Name in einer Zeile (vorher bis zwei, „3 Tage in / Folge“), lieber etwas kleiner.
            Text(badge.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .multilineTextAlignment(.center)
                .lineLimit(MedalLayout.titleLines)
                .minimumScaleFactor(0.75)
            Text(sub)
                .font(.caption2)
                .foregroundStyle(Kitchen.secondary)
                .lineLimit(1)
        }
        // Lauf 15 (P7): Breite aus der sichtbaren Breite der Reihe (`MedalLayout.width(for:)`): auf jedem iPhone genau
        // 3½ Medaillen, die vierte halb, statt fester 100 pt (auf 430 pt Breite stand von der vierten nur ein Rest da).
        .containerRelativeFrame(.horizontal) { length, _ in MedalLayout.width(for: length) }
        .accessibilityElement(children: .combine)
        .accessibilityHint(badge.detail)
    }

    private func medalNote(_ badge: Badge, on: Bool) -> String {
        if on, let date = badges.unlocked[badge.id] {
            return date.formatted(.appDateTime.day().month(.abbreviated).locale(TextLanguage.dates))
        }
        guard let step = BadgeProgress.step(badge.id, counts: badgeCounts) else { return "" }
        return MedalNote.locked(badge.id, step: step)
    }

    /// Dieselben Zahlen wie `Achievements.evaluate` (Lauf 16, F3: dieselbe Funktion `Achievements.counts`).
    private var badgeCounts: BadgeProgress.Counts {
        Achievements.counts(recipes: recipes, pantry: pantry, goal: Achievements.weeklyGoal)
    }

    // Lauf 23 (AF7): `smallPrint` (Kleingedrucktes unten: Gesamtzahl, Wert, Weggeworfenes) entfällt; siehe `ProgressNotes`.
}

/// Lauf 23 (AF7): Kleine Zeilen in der Ring-Karte. Die Gesamtzahl nur, wenn sie von der Monatszahl abweicht (sonst stand
/// „Insgesamt 4 gerettet“ unter „4 Lebensmittel rechtzeitig verbraucht“); der Gesamtwert nie (die Karte nennt den Wert des
/// Monats); Weggeworfenes immer, wenn es etwas gibt. Gleiche Zählweise wie Ring und Abzeichen (`Pantry.rescuedTotal`).
enum ProgressNotes {
    static func lines(month: Int, total: Int, wasted: Int) -> [String] {
        var out: [String] = []
        if total > 0 && total != month { out.append(T("progress.total", total)) }
        if wasted > 0 { out.append(wasted == 1 ? T("progress.wasted.one") : T("progress.wasted", wasted)) }
        return out
    }
}

/// Lauf 23 (AF8): Profil-Symbol rechts in der Oberzeile, gleich auf Start und „Gerettet“ (vorher nur auf „Gerettet“).
/// 24 pt Zeichen, 44 pt Tippfläche, die Zeile wird nicht höher (−10 pt oben und unten).
struct ProfileButton: View {
    static let symbol: String = "person.crop.circle"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: Self.symbol)
                .font(.system(size: 24, weight: .regular))
                .foregroundStyle(Kitchen.ink)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("tab.profile"))
        .padding(.vertical, -10)
    }
}

/// Lauf 17 (S19): Maße auf „Gerettet“, damit die Tagesreihe der Woche in Ruhelage über Verlauf und Menüleiste endet
/// (iPhone 6,9″, 956 pt hoch: vorher Unterkante der Reihe ≈ 859 pt, Verlauf ab ≈ 838 pt). Gespart rund 37 pt:
/// Abstände 14 → 12 (8 pt), Abschnittsluft 8 → 4 (8 pt), Zahl 72 → 64 pt und Glas 130 × 162 → 116 × 140 (≈ 21 pt).
enum ProgressLayout {
    /// Lauf 19 (X11): Serie („Tage in Folge“) mit Kalender statt Flamme; die Flamme bleibt allein für kcal auf der
    /// Rezeptseite (vorher dasselbe Zeichen für beides).
    static let streakSymbol: String = "calendar"
    static let kcalSymbol: String = "flame"
    /// Lauf 20 „Zeitleiste“ (E-4): Ring 104 pt, Strich 10 pt.
    static let ring: CGFloat = 104
    static let ringWidth: CGFloat = 10
    /// Lauf 20 (Bau-Hinweis 5): Kalenderkreise mindestens 44 pt (Tippfläche), 7 Spalten.
    /// Lauf 21 (AC10): 40 pt und 2 pt zwischen den Reihen (vorher 44 und 6): Die Tage sind nicht antippbar (nur
    /// VoiceOver liest sie), eine Tippfläche braucht es nicht; so steht die Liste darunter in Ruhelage ganz über der
    /// Menüleiste. Auf dem kleinsten iPhone (375 pt): 375 − 2 × 20 Rand = 335 ≥ 7 × 40 + 6 × 2 + 2 × 6 Innenrand = 304.
    static let calendarCircle: CGFloat = 40
    static let calendarSpacing: CGFloat = 2
    static let calendarRowSpacing: CGFloat = 2
    static let calendarInset: CGFloat = 6
    /// Lauf 21 (AC9): kleine grüne Zahl oben rechts am Datum (mindestens 16 pt), 4 pt nach außen versetzt.
    static let calendarBadge: CGFloat = 16
    static let calendarBadgeOffset: CGFloat = 4
    /// Lauf 24 (AI8): grüner Punkt der Legende unter der Woche.
    static let legendDot: CGFloat = 8
    static var calendarColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(minimum: calendarCircle), spacing: calendarSpacing), count: 7)
    }
    /// Breite, die der Kalender mindestens braucht (Test gegen 375 pt).
    static var calendarMinWidth: CGFloat { 7 * calendarCircle + 6 * calendarSpacing + 2 * calendarInset }
    static let spacing: CGFloat = 12
    static let numberSize: CGFloat = 64
    /// Lauf 21 (AC10): Zeilen der Liste (Serie, nächstes Abzeichen): Symbol 44, Innenabstand 8 oben und unten.
    static let listIcon: CGFloat = 44
    static let listRowPadding: CGFloat = 8
    static var listRowHeight: CGFloat { listIcon + 2 * listRowPadding }

    /// Lauf 21 (AC10): Nachgemessen im Bild „5-fortschritt“ (Lauf 20, 414 × 900 px für 414 × 896 pt, ≈ 1 px je pt):
    /// Ring-Karte endet bei 349, Kalender 366–665 (5 Reihen), Legende bis 700, Liste ab 714 mit Zeilen von 69 pt,
    /// Menüleiste ab 815, Verlauf 28 pt darüber (ab 787): Die zweite Zeile „Nächstes Abzeichen: Wochen-“ lag halb im
    /// Verlauf, die Zeile „Alle Abzeichen“ darunter unter der Leiste. Jetzt: ohne Legende und ohne die Abstände
    /// `sectionGap` (zweimal 4), Kalender 40 statt 44 pt, Listenzeilen 60 statt 69 pt, „Alle Abzeichen“ in der Liste.
    /// Die Liste endet bei 750 (Monat mit 5 Reihen, wie im Bild) bzw. 792 (6 Reihen, noch über der Leiste); das
    /// Kleingedruckte beginnt ganz unter der Leiste. Getestet (`testLauf21DesignProgressEndsAboveBar`).
    static let measuredRingBottom: CGFloat = 349
    static let measuredBarTop: CGFloat = 815
    /// Kalender-Karte: Innenrand oben und unten 14, Zeile der Wochentage 18 pt.
    static let calendarPadding: CGFloat = 14
    static let weekdayRow: CGFloat = 18
    // Lauf 23 (AF7): `smallPrintGap` und `smallPrintTop` entfallen mit dem Kleingedruckten.

    /// Höhe der Kalender-Karte: Innenrand, Wochentage, je Reihe ein Kreis und ein Abstand davor.
    static func calendarHeight(rows: Int) -> CGFloat {
        let count: CGFloat = CGFloat(rows)
        return 2 * calendarPadding + weekdayRow + count * (calendarCircle + calendarRowSpacing)
    }

    /// Unterkante der Liste (zwei Zeilen und eine Trennlinie) bei einem Monat mit `rows` Reihen.
    static func listBottom(rows: Int) -> CGFloat {
        measuredRingBottom + spacing + calendarHeight(rows: rows) + spacing + 2 * listRowHeight + 1
    }

    /// Lauf 22 (AD4): Der Kalender zeigt nur noch die laufende Woche (`RescueGoal.weekRow`): eine Reihe statt fünf oder
    /// sechs. Die Karte ist 2 × 14 + 18 + 42 = 88 statt 298 pt hoch; die Liste endet bei 349 + 12 + 88 + 12 + 121 = 582
    /// (Bild „5-fortschritt“, Lauf 21: vorher bei 776).
    static let shownRows: Int = 1

    /// Lauf 25 (AJ2): Abzeichen aufgeklappt. Nachgemessen im Bild „5-fortschritt“ (Lauf 24, ≈ 1 px je pt): Ring-Karte bis
    /// 326, Wochenkarte ab 340 (mit Tageszeile und Legende 2 × 14 + 18 + 42 + 8 + 16 = 112, bis 452), Liste ab 464
    /// (zwei Zeilen 60 + 1, Unterzeile des Abzeichens 20 dazu, bis 605), Medaillen ab 617 (Überschrift 20 + 12, Reihe
    /// 4 + 64 + 6 + 16 + 6 + 14 + 4 = 114, bis 763). Verlauf über der Leiste ab 815 − 28 = 787: alles ganz darüber.
    static let badgesOpenByDefault: Bool = true
    static let measuredRingCardBottom: CGFloat = 326
    static let legendRow: CGFloat = 8 + 16
    static let badgeSubLine: CGFloat = 20
    static let badgeHeader: CGFloat = 20 + 12
    static let medalRow: CGFloat = 4 + 64 + 6 + 16 + 6 + 14 + 4
    static var badgesBottom: CGFloat {
        let week: CGFloat = calendarHeight(rows: shownRows) + legendRow
        let list: CGFloat = 2 * listRowHeight + 1 + badgeSubLine
        return measuredRingCardBottom + 14 + week + spacing + list + spacing + badgeHeader + medalRow
    }
}

/// Lauf 12 (M1): Maße der Abzeichen-Reihe auf „Gerettet“ (getestet). 3½ Medaillen auf 393–402 pt Breite:
/// 20 Rand + 3 × (100 + 10) + 50 = 400.
/// Lauf 15 (P7): Breite je Medaille aus der Bildschirmbreite (3½ sichtbar), Kreis 64 statt 70 pt (die Woche rückt höher).
/// Lauf 18 (V8): Die halbe vierte Medaille zeigte einen abgeschnittenen Namen („3 Ta…“). Jetzt vier ganze Medaillen
/// zwischen den Rändern (20 pt links und rechts); was danach kommt, beginnt erst im rechten Rand (Hinweis zum Wischen,
/// ohne angeschnittenen Text). Der Zähler „2 von 7“ steht neben der Überschrift.
enum MedalLayout {
    /// Breite auf 393 pt (Richtwert; tatsächlich `width(for:)`).
    static let width: CGFloat = 80
    static let spacing: CGFloat = 10
    static let titleLines: Int = 1
    /// Lauf 15 (P7): sichtbare Medaillen ab dem linken Rand. Lauf 18 (V8): vier ganze statt 3½.
    static let shown: CGFloat = 4
    static let minWidth: CGFloat = 80
    static let maxWidth: CGFloat = 116
    static let circle: CGFloat = 64
    static let art: CGFloat = 38
    /// Lauf 18 (V8): Auslauf nur über dem rechten Rand (16 statt 24 pt), nicht über der vierten Medaille.
    static let fadeWidth: CGFloat = 16

    /// Lauf 18 (V8): Breite einer Medaille: 20 Rand + 4 × Breite + 3 × Abstand + 20 Rand = Bildschirmbreite.
    static func width(for screenWidth: CGFloat, edge: CGFloat = 20) -> CGFloat {
        let raw: CGFloat = (screenWidth - 2 * edge - (shown - 1) * spacing) / shown
        return min(max(raw, minWidth), maxWidth)
    }

    /// Lauf 18 (V8): rechte Kante der vierten Medaille (muss vor dem rechten Rand enden).
    static func lastShownEdge(screenWidth: CGFloat, edge: CGFloat = 20) -> CGFloat {
        edge + shown * width(for: screenWidth, edge: edge) + (shown - 1) * spacing
    }

    /// Wie viele Medaillen ab dem linken Rand auf eine Breite passen (Bruchteil = Anschnitt).
    static func visible(screenWidth: CGFloat, edge: CGFloat = 20) -> CGFloat {
        (screenWidth - edge + spacing) / (width(for: screenWidth, edge: edge) + spacing)
    }
}

/// Lauf 18 (V8): Unterzeile einer gesperrten Medaille. „Wochenziel 2 von 3“ stand doppelt mit „2 von 3 Reste-Gerichte“
/// in der Karte „Diese Woche“ darunter; das Wochenziel sagt jetzt nur „diese Woche“, die Zahl steht einmal (in der Karte).
enum MedalNote {
    static func locked(_ id: String, step: BadgeProgress.Step) -> String {
        id == "week_goal" ? T("progress.badge.week") : T("progress.of", step.have, step.need)
    }

    /// Lauf 22 (AD3): Unterzeile der Listenzeile „Nächstes Abzeichen“. Beim Wochenziel keine: „2 von 3“ steht schon
    /// einzeilig in der Serien-Zeile darüber („Diese Woche 2 von 3 Reste-Gerichten“); sonst der Stand („2 von 5“).
    /// Lauf 25 (AJ2): Beim Wochenziel wieder ein Stand („Diese Woche 2 von 3“), weil die Serien-Zeile ihn seit Lauf 24
    /// nicht mehr zeigt (vorher: Abzeichen „Wochenziel“ ohne Wert).
    static func listSub(_ step: BadgeProgress.Step) -> String? {
        step.id == "week_goal" ? T("progress.badge.weekHave", step.have, step.need) : T("progress.of", step.have, step.need)
    }

    /// Lauf 25 (AJ2): Titel der Zeile „Nächstes Abzeichen“. Beim Wochenziel die Aufgabe („Nächstes Abzeichen: 3
    /// Reste-Gerichte in einer Woche“) statt des Namens „Wochenziel“: Auf „Gerettet“ steht so nur ein Zielbegriff
    /// (Ring „Ziel 30“). Andere Abzeichen mit ihrem Namen.
    static func listTitle(_ step: BadgeProgress.Step, title: String) -> String {
        step.id == "week_goal" ? T("progress.badges.nextWeek", step.need) : T("progress.badges.nextTitle", title)
    }
}

/// Zeichnung und Farbe je Abzeichen (Medaille aus Kreis und warmem Lebensmittel-Bild, kein eigenes PDF).
enum BadgeArt {
    static func food(_ id: String) -> FoodArt {
        switch id {
        case "first_scan": return .egg
        case "first_cook": return .rice
        case "cook_5": return .tomato
        case "cook_20": return .cheese
        case "rescue_25": return .greens
        case "week_goal": return .zucchini
        case "streak_3": return .carrot
        default: return .jar
        }
    }

    static func tint(_ id: String) -> Color {
        switch id {
        case "first_scan", "cook_20": return Kitchen.dynamic(0xFBEBD3, 0x3A2E1E)
        case "first_cook", "cook_5", "streak_3": return Kitchen.dynamic(0xF9E1D6, 0x3A2620)
        default: return Kitchen.dynamic(0xDDEFE2, 0x1F3326)
        }
    }

    /// Erreichte in der Reihenfolge der Liste, dann gesperrte nach Stand (am weitesten zuerst).
    static func ordered(_ all: [Badge], unlocked: Set<String>, counts: BadgeProgress.Counts) -> [Badge] {
        let done: [Badge] = all.filter { unlocked.contains($0.id) }
        let open: [Badge] = all.filter { !unlocked.contains($0.id) }
        let sorted: [Badge] = open.enumerated().sorted { a, b in
            let fa = BadgeProgress.step(a.element.id, counts: counts)?.fraction ?? 0
            let fb = BadgeProgress.step(b.element.id, counts: counts)?.fraction ?? 0
            return fa != fb ? fa > fb : a.offset < b.offset
        }.map { $0.element }
        return done + sorted
    }
}

/// Fortschrittslinie: Spur und Stand, Höhe und Farben wählbar (Gerettet: 6 pt Grün auf Grün 15 %).
struct ProgressLine: View {
    let fraction: Double
    var height: CGFloat = 2
    var tint: Color = Kitchen.ink
    var track: Color = Kitchen.line

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(tint).frame(width: geo.size.width * CGFloat(min(max(fraction, 0), 1)))
            }
        }
        .frame(height: height)
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @AppStorage(RestlosKeys.reminder) private var reminder = false
    @AppStorage(Staples.key) private var staples = ""
    @AppStorage(RestlosKeys.weeklyGoal) private var storedGoal = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showsRestore = false
    @State private var showsBackup = false
    @State private var backupDocument: BackupDocument?
    @State private var restoreMessage: String?
    @Query private var pantryItems: [PantryItem]
    @Query private var savedRecipes: [SavedRecipe]
    @Query private var shoppingItems: [ShoppingItem]
    @State private var reminderDenied = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    ShareLink(item: KitchenExport.make(pantry: pantryItems, recipes: savedRecipes, shopping: shoppingItems), preview: SharePreview("Restlos.csv")) {
                        Label(T("export.button"), systemImage: "square.and.arrow.up")
                    }
                    .disabled(pantryItems.isEmpty && savedRecipes.isEmpty && shoppingItems.isEmpty)
                } footer: {
                    Text(T("export.footer"))
                }
                // Alles bleibt ohne Anmeldung: Sicherung als Datei, die sich wieder einlesen lässt.
                Section {
                    Button { saveBackup() } label: {
                        Label(T("backup.save"), systemImage: "externaldrive")
                    }
                    .fileExporter(isPresented: $showsBackup, document: backupDocument, contentType: .json,
                                  defaultFilename: KitchenBackup.fileName) { result in
                        if case .failure = result { restoreMessage = T("backup.saveFailed") }
                        backupDocument = nil
                    }
                    .disabled(pantryItems.isEmpty && savedRecipes.isEmpty && shoppingItems.isEmpty)
                    Button { showsRestore = true } label: {
                        Label(T("backup.restore"), systemImage: "arrow.down.doc")
                    }
                } footer: {
                    Text(restoreMessage ?? T("backup.footer"))
                }
                // Lauf 8 (G14, App-Teil): jede eigene Zeile mit Linien-Symbol, damit die Texte gleich weit eingerückt stehen.
                Section {
                    Button { ProfileRedo.start() } label: {
                        Label(T("profile.redo"), systemImage: "slider.horizontal.3")
                    }
                    Picker(selection: Binding(get: { storedGoal > 0 ? storedGoal : Achievements.weeklyGoal },
                                             set: { storedGoal = $0 })) {
                        ForEach(Achievements.weeklyGoalChoices, id: \.self) { value in
                            Text(T("q.goal.\(value)")).tag(value)
                        }
                    } label: {
                        Label(T("profile.goal"), systemImage: "target")
                    }
                    Toggle(isOn: Binding(get: { reminder }, set: { on in
                        Task {
                            if on {
                                reminder = await PantryReminder.enable(context: context)
                                if !reminder { reminderDenied = true }
                            } else {
                                await PantryReminder.disable(context: context)
                                reminder = false
                            }
                        }
                    })) {
                        Label(T("profile.reminder"), systemImage: "bell")
                    }
                    // Abgelehnt: iOS fragt nicht noch einmal. Weg in die iPhone-Einstellungen zeigen.
                    if reminderDenied {
                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        } label: {
                            Label(T("result.pantry.remind.settings"), systemImage: "gear")
                        }
                    }
                } header: {
                    Text(T("profile.kitchen"))
                } footer: {
                    Text(reminderDenied ? T("profile.reminder.denied") : T("profile.reminder.footer"))
                }
                Section {
                    TextField(T("staples.title"), text: $staples, prompt: Text(T("staples.placeholder")).foregroundColor(Kitchen.placeholder),
                              axis: .vertical)
                        .lineLimit(2...5)
                    if Staples.parse(staples).isEmpty {
                        Button { staples = T("staples.defaults") } label: {
                            Label(T("staples.suggest"), systemImage: "text.badge.plus")
                        }
                    }
                } header: {
                    Text(T("staples.title"))
                } footer: {
                    Text(T("staples.footer"))
                }
                // Nur in Testversionen: bisherige oder neue Gestaltung des Starts.
                if LookVariant.isTestBuild {
                    Section {
                        Picker(selection: $lookRaw) {
                            ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                        } label: {
                            Label(T("look.title"), systemImage: "rectangle.on.rectangle")
                        }
                    }
                }
            }
            // Lauf 5: derselbe Creme-Grund wie die App (die Liste des Kerns bringt sonst Grau), Fertig oben rechts (D31).
            .scrollContentBackground(.hidden)
            .background(Kitchen.background.ignoresSafeArea())
            .tint(Kitchen.ink)
            .fileImporter(isPresented: $showsRestore, allowedContentTypes: [.json]) { result in
                restore(result)
            }
            .navigationTitle(T("tab.profile"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
            .task {
                // Erlaubnis in iOS entzogen? Dann zeigt der Schalter „aus“.
                await PantryReminder.syncWithSystem(context: context)
                reminder = UserDefaults.standard.bool(forKey: RestlosKeys.reminder)
                let settings = await UNUserNotificationCenter.current().notificationSettings()
                reminderDenied = NotificationHint.needsSettings(settings.authorizationStatus)
            }
        }
    }

    private func saveBackup() {
        let backup = KitchenBackup.make(pantry: pantryItems, recipes: savedRecipes, shopping: shoppingItems)
        do {
            backupDocument = BackupDocument(data: try backup.data())
            showsBackup = true
        } catch {
            restoreMessage = T("backup.saveFailed")
        }
    }

    /// Sicherung einlesen: Vorhandenes bleibt, nur Fehlendes kommt dazu.
    private func restore(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else {
            restoreMessage = T("backup.failed")
            return
        }
        let access: Bool = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        do {
            let backup: KitchenBackup = try KitchenBackup.read(Data(contentsOf: url))
            let added: Int = try backup.restore(into: context)
            restoreMessage = T("backup.done", added)
            Task { await PantryReminder.syncWithSystem(context: context) }
        } catch {
            // Halb Eingelesenes wieder weg; sonst käme es beim nächsten Versuch doppelt oder später unbemerkt dazu.
            context.rollback()
            restoreMessage = T("backup.failed")
        }
    }

    /// Alles, was die App speichert: Rezepte (mit Fotos), Vorrat, Einkaufsliste, Abzeichen, Grundvorrat, Erinnerungen.
    /// Gespeichertes über `RestlosData.deleteModels` (getestet in `testDeleteAllWipesEveryOwnKey`).
    private func deleteAll() {
        // Ließ sich nichts löschen, bleibt alles stehen, und die App sagt es.
        guard RestlosData.deleteModels(in: context) else {
            SaveNotice.shared.isShown = true
            return
        }
        // Gelöscht heißt gelöscht: Nichts davon kommt über „Rückgängig“ zurück.
        UndoCenter.shared.clear()
        badges.reset()
        reminder = false
        staples = ""
        // Zuletzt: entfernt die Schlüssel ganz (auch die eben geleerten), siehe Test `testDeleteAllWipesEveryOwnKey`.
        RestlosData.wipeDefaults()
        Task { await PantryReminder.removeAll() }
    }
}

/// Lauf 7 (E9): Drei Schritte auf der Seite nach dem Fragebogen, je mit warmer Zeichnung aus dem Katalog (getestet).
/// Lauf 21 (AC7): Symbole passend zum Text statt Tomate und Spinat: Kamera (Foto), Zeitleiste (einsortieren), Pfanne
/// (Rezepte, dasselbe Zeichen wie „Daraus etwas kochen“). AC1: Der zweite Schritt nennt dieselben vier Gruppen wie die
/// Zeitleiste (`TimelineDays.groupTitles`), nicht mehr „drei Fächer: Heute · Morgen und übermorgen · Hat Zeit“.
enum PlanSteps {
    struct Step {
        let symbol: String
        let text: String
    }

    static let symbols: [String] = ["camera", "calendar.day.timeline.left", HomeHeadline.cookSymbol]

    static var all: [Step] {
        [
            Step(symbol: symbols[0], text: T("plan.how.1")),
            Step(symbol: symbols[1], text: T("plan.how.timeline", TimelineDays.groupTitles.joined(separator: " · "))),
            Step(symbol: symbols[2], text: T("plan.how.3"))
        ]
    }
}

/// Nach dem Fragebogen (Design D5, Lauf 5 D19): Titel New York, leerer Kühlschrank als Zeichnung 220 pt
/// „Mach ein Foto, wir sortieren ein“, eine Zeile mit den Antworten, ein Knopf zur Kamera.
struct KitchenProfileView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("plan.title"))
                    .font(Kitchen.titleLarge)
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 24)
                    .accessibilityAddTraits(.isHeader)
                EmptyFridgeView(message: T("plan.fridge"))
                // Lauf 10 (K9): Antworten als Kapseln mit Symbol („2 Personen“, „30 Min.“, „alles“) statt loser grauer Zeile.
                // Lauf 24 (AI15): eine ruhige Zeile „2 Personen · 30 Min. · Keine Einschränkung“ statt drei Kapseln mit
                // Symbol (zweizeilig, eine weitere Rahmenform unter der Karte).
                Text(summary)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Kitchen.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                howItWorks
                    .padding(.top, 6)
            }
            .padding(.horizontal, Kitchen.edge)
            .padding(.bottom, 16)
        }
        .background(Kitchen.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Button {
                    core.wantsImmediateScan = true
                    onContinue()
                } label: {
                    Label(T("scan.title"), systemImage: "camera")
                }
                .buttonStyle(KitchenPrimaryButtonStyle())
                Button(T("plan.later"), action: onContinue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
                    .buttonStyle(KitchenTextButtonStyle())
            }
            .padding(.horizontal, Kitchen.edge)
            .padding(.vertical, 10)
            .background(Kitchen.background)
        }
    }

    /// Lauf 7 (E9): Die leere Fläche unter dem Kühlschrank zeigt in drei gezeichneten Schritten, was nach dem Foto
    /// passiert. Lauf 12 (M6): als eigene Karte `PlanHowCard`, auch auf dem leeren Start.
    private var howItWorks: some View {
        PlanHowCard()
    }

    /// „2 Personen · 30 Min. · alles · ohne Laktose“ (für VoiceOver, sichtbar als Kapseln).
    private var summary: String {
        PlanSummary.chips(answers).map(\.text).joined(separator: " · ")
    }
}

/// Lauf 7 (E9), Lauf 12 (M6): „So geht es weiter“ in drei gezeichneten Schritten (Zutaten erkennen, nach Haltbarkeit
/// einsortieren, drei Rezepte). Nach dem Fragebogen und auf dem leeren Start.
struct PlanHowCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("plan.how.title"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(PlanSteps.all.enumerated()), id: \.offset) { _, step in
                HStack(spacing: 12) {
                    Image(systemName: step.symbol)
                        .font(.system(size: 21, weight: .regular))
                        .foregroundStyle(Kitchen.ink)
                        .frame(width: 48, height: 48)
                        .background(Kitchen.pictureGround, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityHidden(true)
                    Text(step.text)
                        .font(.subheadline)
                        .foregroundStyle(Kitchen.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kitchenCard()
    }
}

/// Lauf 10 (K9): Antworten des Fragebogens als Kapseln mit Symbol (getestet).
enum PlanSummary {
    struct Chip {
        let text: String
        let symbol: String
    }

    static func chips(_ answers: OnboardingAnswers) -> [Chip] {
        let people: Int = answers.int("servings") ?? 2
        var result: [Chip] = [
            Chip(text: people == 1 ? T("plan.people.one") : T("plan.people", people), symbol: "person.2"),
            Chip(text: T("recipe.minutes", answers.int("time") ?? 30), symbol: "clock"),
            Chip(text: dietText(answers["diet"]), symbol: "fork.knife")
        ]
        let list: [String] = answers.list("allergies").filter { $0 != "none" }
        if !list.isEmpty {
            result.append(Chip(text: T("plan.without", list.map { T("q.allergies.\($0)") }.joined(separator: ", ")),
                               symbol: "exclamationmark.shield"))
        }
        return result
    }

    static func dietText(_ diet: String?) -> String {
        switch diet {
        case "vegetarian": return T("q.diet.vegetarian")
        case "vegan": return T("q.diet.vegan")
        default: return T("plan.diet.all")
        }
    }
}
