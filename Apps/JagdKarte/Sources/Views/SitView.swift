import SwiftUI
import SwiftData
import PhotoCore

/// Ansitz heute (Platz 1: Ansitz-B1): Büchsenlicht groß mit Sonnenbogen, Auf-/Untergang, Wind, Mond und
/// „Welcher Sitz passt heute?“ mit kurzer Begründung je Sitz. Alles auf dem iPhone gerechnet.
struct SitView: View {
    @Environment(WindStore.self) private var wind
    @Environment(LocationProvider.self) private var location
    @Environment(CoreServices.self) private var core
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query private var harvests: [Harvest]
    @State private var date = Date()
    @State private var showWind = false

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
                    lightCard
                    HStack(spacing: PremiumMetrics.row) {
                        windTile
                        moonTile
                    }
                    seatSection
                    perSeatSection
                    Text(T("sit.footer")).textRole(.note).foregroundStyle(.secondary)
                }
                .padding(PremiumMetrics.outer)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle(T("sit.title"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    DatePicker("", selection: $date, displayedComponents: .date).labelsHidden()
                }
            }
            .sheet(isPresented: $showWind) { WindPicker().presentationDetents([.medium]) }
        }
    }

    // MARK: Licht

    private var lightCard: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            Text(T("sit.light")).textRole(.note).foregroundStyle(.secondary)
            if let dawn = day.civilDawn, let dusk = day.civilDusk {
                Text("\(dawn.clock) – \(dusk.clock)").textRole(.figure)
            } else {
                Text(T("sit.noLight")).textRole(.bodyStrong)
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
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
    }

    private func labelled(_ title: String, _ value: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value ?? "–").textRole(.bodyStrong).monospacedDigit()
            Text(title).textRole(.note).foregroundStyle(.secondary)
        }
    }

    // MARK: Wind und Mond

    private var windTile: some View {
        Button { showWind = true } label: {
            HStack(spacing: PremiumMetrics.row) {
                ZStack {
                    Circle().stroke(Color.secondary.opacity(0.4), lineWidth: 1.5)
                    Text("N").font(.caption2.weight(.bold)).offset(y: -20)
                    if let w = wind.direction {
                        Image(systemName: "location.north.fill")
                            .foregroundStyle(AppRecipe.dusk)
                            .rotationEffect(.degrees(w.scentDegrees))
                    }
                }
                .frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(wind.direction.map { T("sit.wind", $0.title) } ?? T("wind.choose")).textRole(.bodyStrong)
                    Text(wind.direction == nil ? T("sit.wind.manual") : T("wind.bft", wind.strength)).textRole(.note).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(PremiumMetrics.row)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var moonTile: some View {
        HStack(spacing: PremiumMetrics.row) {
            Image(systemName: moon.waxing ? "moon.circle" : "moon.circle.fill")
                .font(.system(size: 34))
                .foregroundStyle(AppRecipe.dusk)
            VStack(alignment: .leading, spacing: 2) {
                Text(T(moon.phaseKey)).textRole(.bodyStrong)
                Text(T("sit.moonLit", Int((moon.illumination * 100).rounded()))).textRole(.note).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(PremiumMetrics.row)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
    }

    // MARK: Sitze

    private var seatSection: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            Text(T("sit.which")).font(.title3.weight(.bold))
            if seats.isEmpty {
                StateNotice(.empty, title: T("sit.noSeats.title"), message: T("sit.noSeats.message"), symbol: "chair.lounge")
            } else {
                GroupedSection {
                    ForEach(Array(seats.enumerated()), id: \.element.id) { index, f in
                        if index > 0 { GroupedDivider() }
                        HStack(spacing: PremiumMetrics.row) {
                            Circle().fill(AppRecipe.color(f.fit(wind.direction))).frame(width: 12, height: 12)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(f.name).textRole(.bodyStrong)
                                Text(reason(f)).textRole(.note).foregroundStyle(.secondary)
                            }
                            Spacer()
                            FitPill(fit: f.fit(wind.direction))
                        }
                        .padding(.horizontal, PremiumMetrics.outer)
                        .padding(.vertical, PremiumMetrics.row)
                        .accessibilityElement(children: .combine)
                    }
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
            Text(T("sit.perSeat")).font(.title3.weight(.bold))
            if core.purchases.hasAccess {
                if rows.isEmpty {
                    Text(T("sit.perSeat.empty")).textRole(.note).foregroundStyle(.secondary)
                }
                ForEach(rows) { row in
                    HStack(spacing: 8) {
                        Text(row.seat.name).textRole(.note).frame(width: 120, alignment: .leading).lineLimit(1)
                        GeometryReader { g in
                            Capsule().fill(AppRecipe.rust).frame(width: max(8, g.size.width * CGFloat(row.count) / CGFloat(maxCount)))
                        }
                        .frame(height: 8)
                        Text("\(row.count)").textRole(.note).monospacedDigit()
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
            ctx.fill(twilight, with: .color(AppRecipe.dusk.opacity(0.35)))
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
