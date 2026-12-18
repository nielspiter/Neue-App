import SwiftUI
import SwiftData
import PhotoCore

/// „Mein Horoskop“ (SOLL P1, Bildschirm 2): Kreis als feines Messinstrument mit Gradeinteilung, darunter die Planeten-Tabelle;
/// Antippen öffnet die Deutung. Darunter Vergleiche mit Freunden (SOLL P5, V4).
struct ChartScreen: View {
    let birth: BirthData?
    let onSetup: () -> Void
    @State private var selected: Planet?
    @State private var showWheel = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let birth {
                        let chart = NatalChart(birth: birth)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(birth.name.isEmpty ? T("chart.title") : birth.name).font(InkFont.title(26))
                            Text(subtitle(birth)).font(InkFont.small()).foregroundStyle(Ink.mute)
                        }
                        pillars(chart)
                        if chart.ascendant == nil {
                            Text(T("chart.notime")).font(InkFont.small()).foregroundStyle(Ink.mute)
                        }
                        planetTable(chart)
                        wheelButton(chart)
                        CompareSection(myBirth: birth)
                    } else {
                        InkCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(T("setup.title")).font(InkFont.title())
                                InkButton(title: T("setup.button"), action: onSetup)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Ink.sheet)
            .navigationTitle(T("tab.chart"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    /// Platz 1 s2-v3 mit den drei Pfeilern aus v4 (Blindprüfung): Sonne, Mond, Aszendent als drei ruhige Felder über der Tabelle.
    private func pillars(_ chart: NatalChart) -> some View {
        HStack(spacing: 8) {
            pillar(T("body.sun"), chart.positions[.sun].map { TransitText.sign(TransitText.sign(of: $0.longitude)) }, T("chart.pillar.sun"))
            pillar(T("body.moon"), chart.positions[.moon].map { TransitText.sign(TransitText.sign(of: $0.longitude)) }, T("chart.pillar.moon"))
            pillar(T("chart.asc"), chart.ascendant.map { TransitText.sign(TransitText.sign(of: $0)) }, T("chart.pillar.asc"))
        }
    }

    private func pillar(_ title: String, _ value: String?, _ meaning: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(InkFont.small(12)).foregroundStyle(Ink.mute)
            Text(value ?? "–").font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(meaning).font(InkFont.small(12)).foregroundStyle(Ink.midnight)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Ink.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Kleiner Kreis unter der Tabelle; Antippen öffnet ihn groß (Messkreis mit Gradteilung, wie s2-v2).
    private func wheelButton(_ chart: NatalChart) -> some View {
        Button {
            showWheel = true
        } label: {
            HStack(spacing: 14) {
                ChartWheel(chart: chart, selected: nil)
                    .frame(width: 84, height: 84)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("chart.wheel.open")).font(InkFont.text(16, weight: .medium)).foregroundStyle(Ink.ink)
                    Text(T("chart.houses.note")).font(InkFont.small(12)).foregroundStyle(Ink.mute)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Ink.mute)
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showWheel) {
            NavigationStack {
                ScrollView {
                    ChartWheel(chart: chart, selected: selected)
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                        .padding(20)
                }
                .background(Ink.sheet)
                .navigationTitle(T("chart.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("sky.close")) { showWheel = false }
                    }
                }
            }
        }
    }

    private func subtitle(_ birth: BirthData) -> String {
        var style = Date.FormatStyle(date: .long, time: birth.timeKnown ? .shortened : .omitted)
        style.timeZone = TimeZone(identifier: birth.timeZoneID) ?? .gmt
        return "\(birth.instant.formatted(style)) · \(birth.placeName)"
    }

    private func planetTable(_ chart: NatalChart) -> some View {
        VStack(spacing: 0) {
            ForEach(DailyReading.bodies + [.node], id: \.self) { body in
                if let p = chart.positions[body] {
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { selected = selected == body ? nil : body }
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(TransitText.body(body)).font(InkFont.text(16, weight: .medium)).foregroundStyle(Ink.ink)
                                Spacer()
                                Text(TransitText.degree(p.longitude)).font(InkFont.mono(14)).foregroundStyle(Ink.ink)
                                if let house = chart.house(of: p.longitude) {
                                    Text(T("chart.house", house)).font(InkFont.mono(12)).foregroundStyle(Ink.mute).frame(width: 44, alignment: .trailing)
                                }
                            }
                            if selected == body {
                                Text(T("meaning.\(body.rawValue)", TransitText.sign(TransitText.sign(of: p.longitude))))
                                    .font(InkFont.small())
                                    .foregroundStyle(Ink.mute)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Ink.line)
                }
            }
            if let asc = chart.ascendant {
                row(T("chart.asc"), TransitText.degree(asc))
            }
            if let mc = chart.midheaven {
                row(T("chart.mc"), TransitText.degree(mc))
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title).font(InkFont.text(16, weight: .medium))
                Spacer()
                Text(value).font(InkFont.mono(14))
            }
            .padding(.vertical, 12)
            Divider().overlay(Ink.line)
        }
    }
}

/// Horoskop-Kreis: Zeichen-Ring mit Gradstrichen, Aszendent links (wenn bekannt), Planetenpunkte, feine Aspekt-Linien.
struct ChartWheel: View {
    let chart: NatalChart
    var selected: Planet?
    var other: [Planet: EclipticPosition]? = nil

    var body: some View {
        Canvas { context, size in
            let r = min(size.width, size.height) / 2
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let offset = chart.ascendant ?? 0
            func point(_ lon: Double, _ radius: CGFloat) -> CGPoint {
                // Aszendent links (180°), Tierkreis läuft gegen den Uhrzeigersinn.
                let a = (180 + (lon - offset)) * .pi / 180
                return CGPoint(x: c.x + radius * CGFloat(cos(a)), y: c.y - radius * CGFloat(sin(a)))
            }
            let outer = r - 2, inner = r * 0.82, planetR = r * 0.66, aspectR = r * 0.5
            context.stroke(Path(ellipseIn: CGRect(x: c.x - outer, y: c.y - outer, width: outer * 2, height: outer * 2)), with: .color(Ink.line), lineWidth: 1)
            context.stroke(Path(ellipseIn: CGRect(x: c.x - inner, y: c.y - inner, width: inner * 2, height: inner * 2)), with: .color(Ink.line), lineWidth: 1)
            context.stroke(Path(ellipseIn: CGRect(x: c.x - aspectR, y: c.y - aspectR, width: aspectR * 2, height: aspectR * 2)), with: .color(Ink.line), lineWidth: 0.5)
            // Gradstriche: jedes Grad fein, alle 10° länger, Zeichengrenzen durchgehend.
            for deg in stride(from: 0, to: 360, by: 1) {
                let len: CGFloat = deg % 30 == 0 ? (outer - inner) : (deg % 10 == 0 ? 8 : 3)
                var p = Path()
                p.move(to: point(Double(deg), outer))
                p.addLine(to: point(Double(deg), outer - len))
                context.stroke(p, with: .color(deg % 30 == 0 ? Ink.mute.opacity(0.5) : Ink.line), lineWidth: deg % 30 == 0 ? 1 : 0.5)
            }
            for sign in Sign.allCases {
                let mid = Double(sign.rawValue) * 30 + 15
                let text = Text(String(T(sign.key).prefix(3))).font(.system(size: 10, weight: .medium)).foregroundColor(Ink.mute)
                context.draw(text, at: point(mid, (outer + inner) / 2 + 3))
            }
            // Aspekt-Linien zwischen den Planeten.
            for aspect in Aspects.between(chart.positions, chart.positions, sameChart: true) where aspect.a != .node && aspect.b != .node && aspect.kind != .conjunction {
                guard let pa = chart.positions[aspect.a], let pb = chart.positions[aspect.b] else { continue }
                var line = Path()
                line.move(to: point(pa.longitude, aspectR))
                line.addLine(to: point(pb.longitude, aspectR))
                let tense = aspect.kind == .square || aspect.kind == .opposition
                let highlighted = selected == nil || selected == aspect.a || selected == aspect.b
                context.stroke(line, with: .color((tense ? Ink.tense : Ink.midnight).opacity(highlighted ? 0.55 : 0.12)), lineWidth: 0.8)
            }
            // Planeten.
            for (body, pos) in chart.positions where body != .node {
                let p = point(pos.longitude, planetR)
                let isSun = body == .sun
                let size: CGFloat = selected == body ? 12 : 8
                context.fill(Path(ellipseIn: CGRect(x: p.x - size / 2, y: p.y - size / 2, width: size, height: size)), with: .color(isSun ? Ink.sun : Ink.midnight))
                var tick = Path()
                tick.move(to: point(pos.longitude, inner))
                tick.addLine(to: point(pos.longitude, inner - 6))
                context.stroke(tick, with: .color(Ink.midnight), lineWidth: 1)
                let label = Text(String(T("body.\(body.rawValue)").prefix(2))).font(.system(size: 9, weight: .semibold)).foregroundColor(Ink.ink)
                context.draw(label, at: point(pos.longitude, planetR - 14))
            }
            if let other {
                for (body, pos) in other where body != .node {
                    let p = point(pos.longitude, inner - 12)
                    context.stroke(Path(ellipseIn: CGRect(x: p.x - 4, y: p.y - 4, width: 8, height: 8)), with: .color(Ink.midnight), lineWidth: 1.2)
                }
            }
            // Aszendent-Markierung.
            if chart.ascendant != nil {
                var asc = Path()
                asc.move(to: point(offset, outer + 1))
                asc.addLine(to: point(offset, aspectR))
                context.stroke(asc, with: .color(Ink.ink.opacity(0.6)), lineWidth: 1)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("chart.wheel.a11y"))
    }
}

/// Vergleiche (SOLL P5/V4): Personen eintippen, Synastrie auf dem Gerät, ohne Einzelkauf.
struct CompareSection: View {
    let myBirth: BirthData
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Companion.createdAt) private var companions: [Companion]
    @State private var adding = false
    /// Gratis: 2 Vergleiche (Bezahlseite, SOLL 2); mit Plus alle.
    static let freeCompanions = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(T("compare.title")).font(InkFont.title(20))
                Spacer()
                Button {
                    if companions.count < Self.freeCompanions || core.purchases.hasAccess {
                        adding = true
                    } else {
                        core.isPaywallPresented = true
                    }
                } label: {
                    Image(systemName: "plus").font(.system(size: 15, weight: .semibold))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(T("compare.add"))
            }
            if companions.isEmpty {
                Text(T("compare.empty")).font(InkFont.small()).foregroundStyle(Ink.mute)
            }
            ForEach(companions) { companion in
                NavigationLink {
                    CompareDetail(mine: myBirth, companion: companion)
                } label: {
                    HStack {
                        Text(companion.name).font(InkFont.text(16)).foregroundStyle(Ink.ink)
                        Spacer()
                        if let birth = companion.birth {
                            Text(TransitText.sign(TransitText.sign(of: NatalChart(birth: birth).positions[.sun]?.longitude ?? 0)))
                                .font(InkFont.small()).foregroundStyle(Ink.mute)
                        }
                        Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Ink.mute)
                    }
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(isPresented: $adding) {
            CompanionForm { birth in
                context.insert(Companion(name: birth.name, birth: birth))
                try? context.save()
                Achievements.evaluate(entries: 0, companions: companions.count + 1, badges: badges)
                adding = false
            } onCancel: {
                adding = false
            }
        }
    }
}

/// Eingabe einer Person zum Vergleich: dieselbe Geburtsdaten-Seite, aber ohne Speichern als eigene Daten.
struct CompanionForm: View {
    let onSave: (BirthData) -> Void
    let onCancel: () -> Void
    @State private var name = ""
    @State private var day = Calendar.current.date(from: DateComponents(year: 1995, month: 1, day: 1)) ?? .now
    @State private var time = Calendar.current.date(from: DateComponents(year: 1995, month: 1, day: 1, hour: 12)) ?? .now
    @State private var timeKnown = false

    var body: some View {
        NavigationStack {
            Form {
                TextField(T("birth.name"), text: $name)
                DatePicker(T("birth.date"), selection: $day, in: ...Date.now, displayedComponents: .date)
                Toggle(T("birth.time.known"), isOn: $timeKnown)
                if timeKnown {
                    DatePicker(T("birth.time"), selection: $time, displayedComponents: .hourAndMinute)
                }
                Section {
                    Text(T("compare.form.note")).font(.footnote).foregroundStyle(Ink.mute)
                }
            }
            .navigationTitle(T("compare.add"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel"), action: onCancel) }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        // Ohne Ort: Zeitzone des iPhones; Häuser werden für Vergleiche nicht gebraucht.
                        let zone = TimeZone.current.identifier
                        let instant = BirthStore.instant(day: day, time: timeKnown ? time : nil, timeZoneID: zone)
                        onSave(BirthData(name: name.isEmpty ? T("compare.someone") : name, instant: instant, timeKnown: false,
                                         latitude: 0, longitude: 0, placeName: "", timeZoneID: zone))
                    }
                }
            }
        }
    }
}

/// Ergebnis eines Vergleichs: gemeinsamer Kreis + die stärksten Verbindungen mit Satz.
struct CompareDetail: View {
    let mine: BirthData
    let companion: Companion
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let me = NatalChart(birth: mine)
        let them = companion.birth.map { NatalChart(birth: $0).positions } ?? [:]
        let links = Aspects.between(me.positions, them)
            .filter { $0.a != .node && $0.b != .node }
            .sorted { $0.exactness < $1.exactness }
            .prefix(8)
        let harmony = links.isEmpty ? 0 : Double(links.filter { $0.kind == .trine || $0.kind == .sextile }.count) / Double(links.count)
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ChartWheel(chart: me, other: them)
                    .aspectRatio(1, contentMode: .fit)
                Text(T(harmony >= 0.6 ? "compare.easy" : (harmony <= 0.3 ? "compare.growth" : "compare.mixed"), companion.name))
                    .font(InkFont.lead(22))
                ForEach(Array(links.enumerated()), id: \.offset) { _, link in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("compare.link", T("body.\(link.a.rawValue)"), TransitText.aspect(link.kind), T("body.\(link.b.rawValue)")))
                            .font(InkFont.text(15, weight: .medium))
                        Text(T("compare.kind.\(link.kind)")).font(InkFont.small()).foregroundStyle(Ink.mute)
                    }
                    .padding(.vertical, 4)
                }
                Button(role: .destructive) {
                    context.delete(companion)
                    try? context.save()
                    dismiss()
                } label: {
                    Text(T("compare.delete")).font(InkFont.small())
                }
                .padding(.top, 12)
            }
            .padding(20)
        }
        .background(Ink.sheet)
        .navigationTitle(companion.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
