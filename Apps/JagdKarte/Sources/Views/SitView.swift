import SwiftUI
import SwiftData
import PhotoCore

/// Ansitz heute (Entwürfe v3, Platz 1 „Ansitz · Ampel groß“, `entwuerfe/bewertung.md`): oben Wind und Büchsenlicht-Ende als zwei
/// große Zahlen, darunter jeder Sitz als breites Feld mit Farbkante, Wort „passt / knapp / heute nicht“ und Begründung;
/// Sonne, Mond und Sonnenbogen klein darunter. Alles auf dem iPhone gerechnet.
struct SitView: View {
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(CoreServices.self) private var core
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @State private var date = Date()
    @State private var showWind = false
    @State private var pickDay = false

    private var place: Coord { reviere.first?.center ?? location.last ?? DemoData.center }
    private var day: Astro.Day { Astro.day(date, lat: place.lat, lon: place.lon) }
    private var moon: Astro.Moon { Astro.moon(date) }
    private var seats: [Facility] {
        facilities.filter(\.kind.isSeat).sorted { ($0.fit(wind.direction), $0.name) < ($1.fit(wind.direction), $1.name) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    headline
                    bestSeatDial
                    seatSection
                    lightCard
                    moonTile
                    perSeatSection
                    Text(T("sit.footer")).jkRole(.note).foregroundStyle(.secondary)
                }
                .padding(PremiumMetrics.outer)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle(T("sit.title"))
            .toolbar {
                // Runde 4, Nr. 5: Tag wählen mit klarer Beschriftung „Heute ▾“ statt namenloser Datums-Kapsel.
                ToolbarItem(placement: .topBarTrailing) {
                    Button { pickDay = true } label: {
                        HStack(spacing: 4) {
                            Text(Calendar.current.isDateInToday(date) ? T("sit.day.today")
                                 : date.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale)))
                            Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                        }
                        .jkRole(.bodyStrong)
                    }
                    .accessibilityLabel(T("sit.day.pick"))
                }
            }
            .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.medium]) }
            .sheet(isPresented: $pickDay) {
                DatePicker(T("sit.day.pick"), selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                    .presentationDetents([.medium])
            }
        }
    }

    // MARK: Markenzeichen: große Wind-Scheibe des besten Sitzes (Blindtest Runde 3, Nr. 1)

    @ViewBuilder private var bestSeatDial: some View {
        if let best = seats.first {
            let fit = best.fit(wind.direction)
            HStack(spacing: 20) {
                WindCompass(good: best.goodWinds, wind: wind.direction, size: 132)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("sit.best")).jkRole(.note).foregroundStyle(.secondary)
                    Text(best.name).font(JKFont.heading(24)).lineLimit(2).minimumScaleFactor(0.7)
                    Text(fit.title).jkRole(.bodyStrong).foregroundStyle(AppRecipe.color(fit))
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .jkCard()
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: Kopf: Wind und Büchsenlicht als zwei große Zahlen

    private var headline: some View {
        HStack(spacing: 0) {
            Button { showWind = true } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("sit.windNow")).jkRole(.note).foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        if let w = wind.direction {
                            Image(systemName: "location.north.fill")
                                .rotationEffect(.degrees(w.scentDegrees))
                                .accessibilityHidden(true)
                            Text("\(w.title) \(wind.strength)").font(JKFont.display(40)).minimumScaleFactor(0.6).lineLimit(1)
                        } else {
                            Text(T("wind.choose")).font(JKFont.heading(20))
                        }
                    }
                    Text(wind.direction == nil ? T("sit.wind.manual") : (wind.fromForecast ? T("wind.bft.apple", wind.strength) : T("wind.bft", wind.strength))).jkRole(.note).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                .padding(12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Rectangle().fill(AppRecipe.hairline).frame(width: 1).padding(.vertical, 12).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("sit.lightUntil")).jkRole(.note).foregroundStyle(.secondary)
                Text(day.civilDusk?.clock ?? "–").font(JKFont.display(40)).minimumScaleFactor(0.6).lineLimit(1)
                if let dusk = day.civilDusk, dusk > date, Calendar.current.isDate(dusk, inSameDayAs: date) {
                    Text(T("sit.remaining", dusk.timeIntervalSince(date).hoursMinutes)).jkRole(.note).foregroundStyle(.secondary)
                } else {
                    Text(T("sit.light")).jkRole(.note).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
            .padding(12)
            .accessibilityElement(children: .combine)
        }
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
            SunArc(day: day, now: date)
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
        HStack(spacing: PremiumMetrics.row) {
            Image(systemName: moon.waxing ? "moon.circle" : "moon.circle.fill")
                .font(.system(size: 34))
                .foregroundStyle(AppRecipe.ink)
            VStack(alignment: .leading, spacing: 2) {
                Text(T(moon.phaseKey)).jkRole(.bodyStrong)
                Text(T("sit.moonLit", Int((moon.illumination * 100).rounded()))).jkRole(.note).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(PremiumMetrics.row)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .jkCard()
    }

    // MARK: Sitze

    private var seatSection: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            Text(T("sit.which")).font(JKFont.heading(22))
            if seats.isEmpty {
                JKHint(title: T("sit.noSeats.title"), message: T("sit.noSeats.message"))
            } else {
                // Der beste Sitz steht schon groß in der Wind-Scheibe oben; hier nur die übrigen (v6-Nachbau: doppelt).
                ForEach(Array(seats.dropFirst())) { f in
                    let fit = f.fit(wind.direction)
                    HStack(spacing: 14) {
                        WindCompass(good: f.goodWinds, wind: wind.direction, size: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(f.name).font(JKFont.heading(20))
                                Spacer(minLength: 8)
                                Text(fit.title).jkRole(.bodyStrong).foregroundStyle(fit == .unknown ? Color.secondary : AppRecipe.color(fit))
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
        guard let w = wind.direction else { return T("seat.goodWinds", good) }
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
    let now: Date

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
