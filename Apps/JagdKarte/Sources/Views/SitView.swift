import SwiftUI
import SwiftData
import PhotoCore

/// Ansitz (Design-Blindprüfung D5): der Wind-Kompass groß in der Mitte mit dem Büchsenlicht als Außenbogen, darunter der beste
/// oder der gewählte Sitz, dann Wind und Licht als zwei Zahlen, die übrigen Sitze, Sonne und Mond. Alles auf dem iPhone gerechnet.
struct SitView: View {
    @Environment(WindStore.self) private var wind
    @Environment(SitPlan.self) private var plan
    @Environment(LocationProvider.self) private var location
    @Environment(CoreServices.self) private var core
    @Environment(\.now) private var now
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @AppStorage(Ground.storageKey) private var revierRaw = ""
    /// Gewählter anderer Tag; `nil` = heute, dann läuft die Uhr mit.
    @State private var picked: Date? = ScreenshotSupport.tomorrow ? Calendar.current.date(byAdding: .day, value: 1, to: AppClock.now) : nil
    @State private var showWind = false
    @State private var pickDay = false

    private var date: Date { picked ?? now }
    private var isToday: Bool { Calendar.current.isDate(date, inSameDayAs: now) }
    private var revier: Revier? { Ground.current(reviere, revierRaw) }
    private var place: Coord? { Ground.place(revier, facilities) ?? location.last }
    private var day: Astro.Day { place.map { Astro.day(date, lat: $0.lat, lon: $0.lon) } ?? Astro.Day() }
    private var moon: Astro.Moon { Astro.moon(date) }
    /// Wind für den gezeigten Tag; an anderen Tagen nur aus der Vorhersage, nie der heutige Wert.
    private var dayWind: DayWind? { wind.wind(on: date, lightEnd: day.civilDusk) }
    private var seats: [Facility] { Ground.seats(facilities, in: reviere.count > 1 ? revier : nil, wind: dayWind?.direction) }
    /// Heute gewählter Sitz („Hier ansitzen“).
    private var chosen: Facility? { isToday ? facilities.first { $0.id == plan.seatID } : nil }
    private var hero: Facility? { chosen ?? seats.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    heroDial
                    headline
                    seatSection
                    if place != nil { lightCard }
                    moonTile
                    perSeatSection
                    Text(T("sit.footer")).jkRole(.note).foregroundStyle(.secondary)
                }
                .padding(PremiumMetrics.outer)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle(T("sit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if reviere.count > 1 {
                    ToolbarItem(placement: .topBarLeading) {
                        Menu {
                            ForEach(reviere) { r in Button(r.name) { revierRaw = r.id.uuidString } }
                        } label: { Label(revier?.name ?? "", systemImage: "mappin.and.ellipse") }
                    }
                }
                // Runde 4, Nr. 5: Tag wählen mit klarer Beschriftung „Heute ▾“ statt namenloser Datums-Kapsel.
                ToolbarItem(placement: .topBarTrailing) {
                    Button { pickDay = true } label: {
                        HStack(spacing: 4) {
                            Text(isToday ? T("sit.day.today") : date.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale)))
                            Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                        }
                        .jkRole(.bodyStrong)
                    }
                    .accessibilityLabel(T("sit.day.pick"))
                }
            }
            .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.medium, .large]) }
            .sheet(isPresented: $pickDay) {
                DatePicker(T("sit.day.pick"), selection: Binding(get: { date }, set: {
                    picked = Calendar.current.isDate($0, inSameDayAs: now) ? nil : $0
                    pickDay = false
                }), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                    .presentationDetents([.medium])
            }
        }
    }

    // MARK: Markenzeichen: großer Wind-Kompass

    /// Rest des heutigen Büchsenlichts (0…1); an anderen Tagen der volle Bogen.
    private var daylight: Double? {
        guard let dawn = day.civilDawn, let dusk = day.civilDusk, dusk > dawn else { return nil }
        guard isToday else { return 1 }
        return min(max(dusk.timeIntervalSince(date) / dusk.timeIntervalSince(dawn), 0), 1)
    }

    private var heroDial: some View {
        VStack(spacing: 14) {
            WindCompass(good: hero?.goodWinds ?? [], wind: dayWind?.direction, size: 220, daylight: daylight)
            if dayWind == nil, !isToday {
                VStack(spacing: 4) {
                    Text(T("sit.windUnknown")).font(JKFont.heading(22))
                    Text(T("sit.windUnknown.d")).jkRole(.note).foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
            } else if dayWind == nil {
                if let chosen {
                    Text(T("sit.yours")).jkRole(.note).foregroundStyle(.secondary)
                    Text(chosen.name).font(JKFont.heading(30)).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                }
                Button { showWind = true } label: {
                    Text(T("wind.choose")).font(JKFont.bodyStrong).foregroundStyle(AppRecipe.onInk)
                        .padding(.horizontal, 28).frame(minHeight: 50).background(AppRecipe.ink, in: Capsule())
                }
                .buttonStyle(.plain)
            } else if let hero {
                let fit = hero.fit(dayWind?.direction)
                VStack(spacing: 4) {
                    Text(chosen == nil ? T("sit.best") : T("sit.yours")).jkRole(.note).foregroundStyle(.secondary)
                    Text(hero.name).font(JKFont.heading(30)).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                    Text(fit.title).jkRole(.bodyStrong).foregroundStyle(fit == .unknown ? Color.secondary : AppRecipe.color(fit))
                    Text(reason(hero)).jkRole(.note).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .accessibilityElement(children: .combine)
                if chosen != nil {
                    Button(T("sit.showBest")) { plan.clear() }.jkRole(.bodyStrong).frame(minHeight: 44)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .jkCard()
    }

    // MARK: Wind und Büchsenlicht als zwei große Zahlen

    private var headline: some View {
        HStack(alignment: .top, spacing: 0) {
            Button { showWind = true } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(isToday ? T("sit.windNow") : T("sit.windThen")).jkRole(.note).foregroundStyle(.secondary)
                    if let w = dayWind {
                        Text("\(w.direction.title) \(w.strength)").font(JKFont.display(40)).minimumScaleFactor(0.6).lineLimit(1)
                    } else {
                        Text(isToday ? T("wind.choose") : T("sit.unknown")).font(JKFont.heading(20)).frame(minHeight: 48)
                    }
                    Text(isToday ? wind.stateText ?? T("sit.wind.manual") : dayWind == nil ? T("wind.forecast") : T("wind.source.apple"))
                        .jkRole(.note).foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                .padding(12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Rectangle().fill(AppRecipe.hairline).frame(width: 1).padding(.vertical, 12).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("sit.lightUntil")).jkRole(.note).foregroundStyle(.secondary)
                Text(day.civilDusk?.clock ?? "–").font(JKFont.display(40)).minimumScaleFactor(0.6).lineLimit(1)
                Group {
                    if place == nil {
                        Text(T("sit.noPlace"))
                    } else if isToday, let dusk = day.civilDusk, dusk > now {
                        Text(T("sit.remaining", dusk.timeIntervalSince(now).hoursMinutes))
                    } else {
                        Text(T("sit.light"))
                    }
                }
                .jkRole(.note).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            .padding(12)
            .accessibilityElement(children: .combine)
        }
        .fixedSize(horizontal: false, vertical: true)
        .jkCard()
    }

    // MARK: Licht

    private var lightCard: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            Text(T("sit.light")).jkRole(.note).foregroundStyle(.secondary)
            if let dawn = day.civilDawn, let dusk = day.civilDusk {
                // Runde 3, Nr. 6: Ende steht schon groß oben – hier nur noch klein die ganze Spanne.
                Text("\(dawn.clock) – \(dusk.clock)").jkRole(.bodyStrong).monospacedDigit()
            } else {
                Text(T("sit.noLight")).jkRole(.bodyStrong)
            }
            SunArc(day: day, now: isToday ? now : nil)
                .frame(height: 84)
                .accessibilityHidden(true)
            HStack {
                labelled(T("sit.sunrise"), day.sunrise?.clock)
                Spacer()
                labelled(T("sit.sunset"), day.sunset?.clock)
                Spacer()
                labelled(T("sit.night"), day.nightStarts?.clock)
            }
        }
        .padding(PremiumMetrics.outer)
        .jkCard()
    }

    private func labelled(_ title: String, _ value: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value ?? "–").jkRole(.bodyStrong).monospacedDigit()
            Text(title).jkRole(.note).foregroundStyle(.secondary)
        }
    }

    // MARK: Mond

    private var moonTile: some View {
        let times = place.map { Astro.moonTimes(date, lat: $0.lat, lon: $0.lon) }
        return HStack(spacing: PremiumMetrics.row) {
            Image(systemName: moon.symbol)
                .font(.system(size: 34))
                .foregroundStyle(AppRecipe.ink)
            VStack(alignment: .leading, spacing: 2) {
                Text(T(moon.phaseKey)).jkRole(.bodyStrong)
                Text(T("sit.moonLit", Int((moon.illumination * 100).rounded()))).jkRole(.note).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if let times {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(T("sit.sunrise")) \(times.rise?.clock ?? "–")")
                    Text("\(T("sit.sunset")) \(times.set?.clock ?? "–")")
                }
                .jkRole(.note).monospacedDigit()
            }
        }
        .padding(PremiumMetrics.row)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .jkCard()
        .accessibilityElement(children: .combine)
    }

    // MARK: Sitze

    @ViewBuilder private var seatSection: some View {
        let others = seats.filter { $0.id != hero?.id }
        if seats.isEmpty {
            JKHint(title: T("sit.noSeats.title"), message: T("sit.noSeats.message"))
        } else if !others.isEmpty {
            VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
                Text(T("sit.which")).font(JKFont.heading(22))
                ForEach(others) { f in
                    let fit = f.fit(dayWind?.direction)
                    HStack(spacing: 14) {
                        WindCompass(good: f.goodWinds, wind: dayWind?.direction, size: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(f.name).font(JKFont.heading(20))
                                Spacer(minLength: 8)
                                // Ohne Wind für den Tag kein Urteil.
                                if dayWind != nil {
                                    Text(fit.title).jkRole(.bodyStrong).foregroundStyle(fit == .unknown ? Color.secondary : AppRecipe.color(fit))
                                }
                            }
                            Text(reason(f)).jkRole(.note).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(14)
                    .jkCard()
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func reason(_ f: Facility) -> String {
        let good = f.goodWinds.map(\.title).joined(separator: ", ")
        if f.goodWinds.isEmpty { return T("sit.reason.noWinds") }
        guard let w = dayWind?.direction else { return T("seat.goodWinds", good) }
        switch f.fit(w) {
        case .good: return T("sit.reason.good", w.title, good)
        case .borderline: return T("sit.reason.borderline", good)
        case .bad: return T("sit.reason.bad", WindDir.nearest(w.scentDegrees).title, good)
        case .unknown: return T("seat.goodWinds", good)
        }
    }

    /// Strecke je Sitz (Wärmekarte als Balken) – mit Premium.
    private var perSeatSection: some View {
        let counts = Tally.perFacility(harvests.map(\.facilityID))
        let rows = seats.map { SeatCount(seat: $0, count: counts[$0.id] ?? 0) }.filter { $0.count > 0 }.sorted { $0.count > $1.count }
        let maxCount = rows.first?.count ?? 1
        return VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            Text(T("sit.perSeat")).font(JKFont.heading(22))
            if core.purchases.hasAccess {
                if rows.isEmpty {
                    Text(T("sit.perSeat.empty")).jkRole(.note).foregroundStyle(.secondary)
                }
                ForEach(rows) { row in
                    HStack(spacing: 8) {
                        Text(row.seat.name).jkRole(.note).frame(width: 120, alignment: .leading).lineLimit(1)
                        GeometryReader { g in
                            Capsule().fill(AppRecipe.signal).frame(width: max(8, g.size.width * CGFloat(row.count) / CGFloat(maxCount)))
                        }
                        .frame(height: 8)
                        Text("\(row.count)").jkRole(.note).monospacedDigit()
                    }
                }
            } else {
                Button { core.isPaywallPresented = true } label: {
                    Label(T("sit.perSeat.locked"), systemImage: "lock").frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondary)
            }
        }
    }
}

/// Sonnenbogen vom Aufgang bis zum Untergang; die helle Fläche reicht von Dämmerungsbeginn bis -ende.
struct SunArc: View {
    let day: Astro.Day
    /// Sonnenpunkt; `nil` an anderen Tagen.
    let now: Date?

    var body: some View {
        Canvas { ctx, size in
            guard let rise = day.sunrise, let set = day.sunset, let dawn = day.civilDawn, let dusk = day.civilDusk else { return }
            let start = dawn.timeIntervalSince1970, end = dusk.timeIntervalSince1970
            func x(_ d: Date) -> CGFloat { CGFloat((d.timeIntervalSince1970 - start) / (end - start)) * size.width }
            let base = size.height - 6
            var horizon = Path()
            horizon.move(to: CGPoint(x: 0, y: base))
            horizon.addLine(to: CGPoint(x: size.width, y: base))
            ctx.stroke(horizon, with: .color(.secondary.opacity(0.4)), lineWidth: 1)
            var arc = Path()
            let x0 = x(rise), x1 = x(set)
            arc.move(to: CGPoint(x: x0, y: base))
            arc.addQuadCurve(to: CGPoint(x: x1, y: base), control: CGPoint(x: (x0 + x1) / 2, y: -size.height * 0.6))
            ctx.stroke(arc, with: .color(AppRecipe.borderline), lineWidth: 3)
            var twilight = Path()
            twilight.addRoundedRect(in: CGRect(x: 0, y: base - 3, width: size.width, height: 6), cornerSize: CGSize(width: 3, height: 3))
            ctx.fill(twilight, with: .color(AppRecipe.ink.opacity(0.35)))
            guard let now else { return }
            let t = min(max(now.timeIntervalSince1970, start), end)
            let tx = CGFloat((t - start) / (end - start)) * size.width
            let p = (tx - x0) / max(x1 - x0, 1)
            let ty: CGFloat = (p >= 0 && p <= 1) ? base - 4 * p * (1 - p) * (base + size.height * 0.6) / 2 : base
            ctx.fill(Path(ellipseIn: CGRect(x: tx - 7, y: ty - 7, width: 14, height: 14)), with: .color(AppRecipe.borderline))
        }
    }
}

struct SeatCount: Identifiable {
    var seat: Facility
    var count: Int
    var id: UUID { seat.id }
}

extension TimeInterval {
    /// Restzeit „2 h 18 min“ in der gewählten App-Sprache.
    var hoursMinutes: String {
        Duration.seconds(self).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated).locale(LanguageChoice.locale))
    }
}
