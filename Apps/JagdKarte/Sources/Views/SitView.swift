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
    @AppStorage("map.revier") private var revierRaw = ""
    @State private var date = ScreenshotSupport.now
    /// Heute gewählt: die Uhr läuft mit (Restzeit zählt herunter, nach Mitternacht der neue Tag) – Nachprüfung P4/D5.
    @State private var followNow = true
    @State private var showWind = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var pickDay = false

    /// Ort für Licht und Mond: gewähltes Revier, sonst eigener Standort. Ohne Ort kein erfundener Ort (Prüfung 22.12., P2).
    private var place: Coord? { (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first)?.center ?? location.last }
    private var day: Astro.Day? { place.map { Astro.day(date, lat: $0.lat, lon: $0.lon) } }
    private var moon: Astro.Moon { Astro.moon(date) }
    private var isToday: Bool { Calendar.current.isDate(date, inSameDayAs: ScreenshotSupport.now) }
    /// Wind für den gewählten Tag: heute der aktuelle, sonst Apple-Stundenwert zum Lichtende – nie der heutige Handwert (P4).
    private var shown: WindStore.HourWind? { wind.wind(at: isToday ? date : (day?.civilDusk ?? date), now: ScreenshotSupport.now) }
    private var dir: WindDir? { shown?.direction }
    private var seats: [Facility] {
        facilities.filter(\.kind.isSeat).sorted { ($0.fit(dir), $0.name) < ($1.fit(dir), $1.name) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    bestSeatDial
                    headline
                    weatherAttribution
                    seatSection
                    if day != nil {
                        lightCard
                    } else {
                        JKHint(title: T("sit.noPlace.title"), message: T("sit.noPlace.message"))
                    }
                    moonTile
                    perSeatSection
                    Text(footer).jkRole(.note).foregroundStyle(.secondary)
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
            .task {
                while !Task.isCancelled {
                    // Nachprüfung R2: ein vorab gewählter Tag, der inzwischen heute ist, läuft ebenfalls mit.
                    if followNow || Calendar.current.isDate(date, inSameDayAs: ScreenshotSupport.now) {
                        followNow = true
                        date = ScreenshotSupport.now
                    }
                    try? await Task.sleep(for: .seconds(60))
                }
            }
            .onChange(of: date) { _, d in followNow = Calendar.current.isDate(d, inSameDayAs: ScreenshotSupport.now) }
            .onChange(of: scenePhase) { _, phase in if phase == .active, followNow { date = ScreenshotSupport.now } }
            .sheet(isPresented: $pickDay) {
                DatePicker(T("sit.day.pick"), selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
                    .presentationDetents([.medium])
            }
        }
    }

    private var footer: String {
        // Nachprüfung R2: ohne Bundesland-Wahl immer sagen, dass hier deutsches Recht gilt (AT/CH haben eigene Regeln).
        return T("sit.footer") + " " + T("law.short")
    }

    /// Anteil des Büchsenlichts, der heute noch bleibt (für den Bogen um den Kompass).
    private var lightLeft: Double {
        guard let day, let dawn = day.civilDawn, let dusk = day.civilDusk, dusk > dawn else { return 0 }
        guard isToday else { return 1 }
        return min(max(dusk.timeIntervalSince(date) / dusk.timeIntervalSince(dawn), 0), 1)
    }

    // MARK: Markenzeichen: großer Kompass des besten Sitzes (Designprüfung D5: Kompass ist der Held)

    @ViewBuilder private var bestSeatDial: some View {
        if let best = seats.first {
            let fit = best.fit(dir)
            VStack(spacing: 12) {
                ZStack {
                    // Büchsenlicht als Außenbogen 6 pt in #FFC400: so viel Licht bleibt heute noch.
                    Circle().stroke(AppRecipe.hairline, lineWidth: 6).frame(width: 220, height: 220)
                    Circle().trim(from: 0, to: lightLeft)
                        .stroke(Color(red: 1, green: 0xC4 / 255, blue: 0), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 220, height: 220)
                        .accessibilityHidden(true)
                    WindCompass(good: best.goodWinds, wind: dir, size: 196)  // Lauf 4 (D21): weitere Sitze ohne Scrollen sichtbar
                }
                .padding(.top, 8)
                VStack(spacing: 4) {
                    Text(T("sit.best")).font(.system(size: 15, weight: .medium)).foregroundStyle(.secondary)
                    Text(best.name).font(JKFont.heading(30)).lineLimit(1).minimumScaleFactor(0.6)
                    if let symbol = fit.symbol {
                        Label(fit.title, systemImage: symbol).jkRole(.bodyStrong).foregroundStyle(AppRecipe.color(fit))
                    } else {
                        Text(isToday ? T("sit.reason.noWind") : T("sit.wind.unknownDay")).jkRole(.bodyStrong).foregroundStyle(.secondary)
                    }
                }
                // Designprüfung R3: der gelbe Bogen braucht eine Erklärung.
                if day != nil {
                    Label(T("sit.lightRing"), systemImage: "circle.dashed").font(.system(size: 13)).foregroundStyle(.secondary)
                }
                Spacer().frame(height: 4)
            }
            .frame(maxWidth: .infinity)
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
                    Text(isToday ? T("sit.windNow") : T("sit.windAtDusk")).jkRole(.note).foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        if let shown {
                            Image(systemName: "location.north.fill")
                                .rotationEffect(.degrees(shown.direction.scentDegrees))
                                .accessibilityHidden(true)
                            Text("\(shown.direction.title) \(shown.strength)").font(JKFont.display(40)).minimumScaleFactor(0.6).lineLimit(1)
                        } else {
                            Text(isToday ? T("wind.choose") : T("sit.wind.unknownDay")).font(JKFont.heading(20)).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Text(windNote).jkRole(.note).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
                .padding(12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!isToday)
            Rectangle().fill(AppRecipe.hairline).frame(width: 1).padding(.vertical, 12).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("sit.lightUntil")).jkRole(.note).foregroundStyle(.secondary)
                Text(day?.civilDusk?.clock ?? "–").font(JKFont.display(40)).minimumScaleFactor(0.6).lineLimit(1)
                if let dusk = day?.civilDusk, dusk > date, Calendar.current.isDate(dusk, inSameDayAs: date) {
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

    /// Herkunft und Uhrzeit des Windes (P1/P4).
    private var windNote: String {
        guard let shown else { return isToday ? T("sit.wind.manual") : T("sit.wind.unknownDay.note") }
        if !isToday { return T("wind.forecastHour", shown.date.clock) }
        let source = wind.fromForecast ? T("wind.bft.apple", shown.strength) : T("wind.bft", shown.strength)
        return wind.updatedAt.map { source + " · " + $0.clock } ?? source  // D15: einzeilig, keine Uhrzeit-Waise
    }

    /// Pflichthinweis Apple Wetter dort, wo Apple-Wind gezeigt wird.
    @ViewBuilder private var weatherAttribution: some View {
        if wind.fromForecast, let a = wind.attribution {
            HStack {
                AsyncImage(url: a.combinedMarkLightURL) { $0.resizable().scaledToFit() } placeholder: { Color.clear }.frame(height: 12)
                Spacer()
                Link(T("wind.legal"), destination: a.legalPageURL).font(.system(size: 13))
            }
        }
    }

    // MARK: Licht

    @ViewBuilder private var lightCard: some View {
        if let day {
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
                    let fit = f.fit(dir)
                    HStack(spacing: 14) {
                        WindCompass(good: f.goodWinds, wind: dir, size: 52)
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
        guard let w = dir else { return isToday ? T("seat.goodWinds", good) : T("sit.wind.unknownDay") }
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
