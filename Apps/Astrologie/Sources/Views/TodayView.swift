import SwiftUI
import PhotoCore

/// Texte rund um Transite (Planet, Aspekt, Zeichen) an einer Stelle.
enum TransitText {
    static func body(_ b: Body) -> String { T("body.\(b.rawValue)") }
    static func aspect(_ k: AspectKind) -> String { T("aspect.\(k)") }
    static func sign(_ s: Sign) -> String { T(s.key) }

    /// „Mond Quadrat Geburts-Sonne“.
    static func why(_ hit: TransitHit) -> String {
        T("why.fmt", body(hit.transiting), aspect(hit.kind), body(hit.natal))
    }

    /// Aus einem Tagebuch-Schlüssel wie "moon.square.sun".
    static func label(key: String) -> String {
        let parts = key.split(separator: ".").map(String.init)
        guard parts.count == 3, let a = Body(rawValue: parts[0]), let n = Body(rawValue: parts[2]),
              let k = AspectKind.allCases.first(where: { "\($0)" == parts[1] }) else { return key }
        return T("why.fmt", body(a), aspect(k), body(n))
    }

    static func sign(of longitude: Double) -> Sign { Sign(rawValue: Int(Ephemeris.norm(longitude) / 30) % 12) ?? .aries }

    /// „14° Zwillinge“.
    static func degree(_ longitude: Double) -> String {
        let l = Ephemeris.norm(longitude)
        return "\(Int(l.truncatingRemainder(dividingBy: 30)))° \(sign(sign(of: l)))"
    }
}

/// Startseite „Heute“ (SOLL P3, Bildschirm 1): großer Tagessatz, darunter Tun/Lassen mit Warum, Mond heute, Tagebuch-Einstieg.
/// Aufbau anders als der Marktführer: Satz in normaler Schreibung (keine Großbuchstaben), Tun/Lassen als zwei Spalten mit Begründung
/// zum Antippen, eigener Punkt-Streifen für das Tagebuch (SOLL 9).
struct TodayView: View {
    let birth: BirthData?
    let onDiary: () -> Void
    let onQuickEntry: () -> Void
    let onSetup: () -> Void

    @State private var openHint: String?
    @State private var showTransits = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if let birth {
                        let reading = DailyReading(natal: NatalChart(birth: birth).positions, date: .now)
                        MoonDayArc(birth: birth)
                        header(reading)
                        hints(reading)
                        diaryActions(reading)
                        transitsCard(reading)
                    } else {
                        setupCard
                    }
                    Text(T("note.entertainment"))
                        .font(InkFont.small(12))
                        .foregroundStyle(Ink.mute)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Ink.sheet)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func header(_ reading: DailyReading) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Circle().fill(Ink.sun).frame(width: 8, height: 8)
                Text(Date.now, format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.mute)
                Spacer()
                Text(T("today.moon", TransitText.sign(reading.moonSign)))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.mute)
            }
            Text(T(reading.headlineKey))
                .font(InkFont.lead())
                .foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let first = reading.hits.first {
                Text(T("today.because", TransitText.why(first)))
                    .font(InkFont.small())
                    .foregroundStyle(Ink.midnight)
            }
        }
        .padding(.top, 8)
    }

    private func hints(_ reading: DailyReading) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Rectangle().fill(Ink.line).frame(height: 1)
            hintColumn(title: T("today.do"), hints: reading.dos, mark: "plus")
            hintColumn(title: T("today.dont"), hints: reading.donts, mark: "minus")
        }
    }

    private func hintColumn(title: String, hints: [DailyHint], mark: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            InkLabel(text: title)
            ForEach(hints) { hint in
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { openHint = openHint == hint.key ? nil : hint.key }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Image(systemName: mark).font(.system(size: 10, weight: .semibold)).foregroundStyle(Ink.mute)
                            Text(T(hint.key)).font(InkFont.text(15)).foregroundStyle(Ink.ink).multilineTextAlignment(.leading)
                        }
                        if openHint == hint.key {
                            Text(hint.hit.map(TransitText.why) ?? T("why.generic"))
                                .font(InkFont.small(12))
                                .foregroundStyle(Ink.midnight)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Platz 1 s1-v3 mit Verbesserungen der Blindprüfung: Hauptknopf „Foto vom Tag“, daneben „Satz“, darunter der Tagebuch-Streifen klein,
    /// „Teilen“ als Zweitknopf (Tagessatz als Text).
    private func diaryActions(_ reading: DailyReading) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                InkButton(title: T("today.diary.photo"), systemImage: "camera", action: onDiary)
                InkOutlineButton(title: T("today.diary.text"), action: onQuickEntry)
                    .frame(maxWidth: 120)
            }
            InkCard(padding: 14) {
                DiarySection()
            }
            ShareLink(item: shareText(reading)) {
                Label(T("today.share"), systemImage: "square.and.arrow.up")
                    .font(InkFont.text(15, weight: .medium))
                    .foregroundStyle(Ink.midnight)
            }
        }
    }

    private func shareText(_ reading: DailyReading) -> String {
        var text = T(reading.headlineKey)
        if let first = reading.hits.first { text += "\n" + T("today.because", TransitText.why(first)) }
        return text + "\n– Aspekta"
    }

    private func transitsCard(_ reading: DailyReading) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation { showTransits.toggle() }
            } label: {
                HStack {
                    Text(T("today.deeper")).font(InkFont.title(18)).foregroundStyle(Ink.ink)
                    Spacer()
                    Image(systemName: showTransits ? "chevron.up" : "chevron.down").foregroundStyle(Ink.mute)
                }
            }
            .buttonStyle(.plain)
            if showTransits {
                ForEach(Array(reading.hits.enumerated()), id: \.offset) { _, hit in
                    HStack(alignment: .firstTextBaseline) {
                        Circle()
                            .fill(hit.kind == .square || hit.kind == .opposition ? Ink.tense : Ink.midnight)
                            .frame(width: 8, height: 8)
                        Text(TransitText.why(hit)).font(InkFont.text(15))
                        Spacer()
                        Text(T("today.orb", hit.exactness.oneDecimal)).font(InkFont.mono()).foregroundStyle(Ink.mute)
                    }
                }
                Text(T("today.deeper.note")).font(InkFont.small(12)).foregroundStyle(Ink.mute)
            }
        }
    }

    private var setupCard: some View {
        InkCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("setup.title")).font(InkFont.title())
                Text(T("setup.text")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                InkButton(title: T("setup.button"), action: onSetup)
            }
        }
    }
}

/// „Himmelsuhr“ (Platz 1 s1-v3): Der Bogen ist der heutige Tag von 0 bis 24 Uhr. Dick in der Akzentfarbe: die Zeit, in der der Mond
/// über dem Horizont steht; oranger Punkt: jetzt. Gerechnet auf dem Gerät am letzten bekannten Ort (Himmel-Ansicht), sonst am Geburtsort.
struct MoonDayArc: View {
    let birth: BirthData

    private struct DayPlan {
        var up: [Bool]          // je Viertelstunde: Mond über dem Horizont?
        var rise: Date?
        var set: Date?
        var nowFraction: Double
    }

    /// Ergebnis je Tag und Ort merken: 97 Himmelsrechnungen nicht bei jedem Neuzeichnen wiederholen.
    @MainActor private static var cache: (key: String, plan: DayPlan)?

    @MainActor private var plan: DayPlan {
        let storedLat = UserDefaults.standard.object(forKey: "sky.lastLat") as? Double
        let storedLon = UserDefaults.standard.object(forKey: "sky.lastLon") as? Double
        let lat: Double = storedLat ?? birth.latitude
        let lon: Double = storedLon ?? birth.longitude
        let start = Calendar.current.startOfDay(for: .now)
        let fraction = min(1, max(0, Date.now.timeIntervalSince(start) / 86_400))
        let key = "\(start.timeIntervalSince1970)|\(Int(lat * 10))|\(Int(lon * 10))"
        if let cached = Self.cache, cached.key == key {
            var p = cached.plan
            p.nowFraction = fraction
            return p
        }
        var up: [Bool] = []
        var rise: Date?
        var set: Date?
        for i in 0...96 {
            let date = start.addingTimeInterval(Double(i) * 900)
            let isUp = (Sky.now(date, latitude: lat, longitude: lon)[.moon]?.altitude ?? -1) > 0
            if let last = up.last {
                if isUp && !last && rise == nil { rise = date }
                if !isUp && last && set == nil { set = date }
            }
            up.append(isUp)
        }
        let result = DayPlan(up: up, rise: rise, set: set, nowFraction: fraction)
        Self.cache = (key, result)
        return result
    }

    var body: some View {
        let p = plan
        VStack(alignment: .leading, spacing: 6) {
            Canvas { context, size in
                let r = min(size.width / 2, size.height) - 6
                let c = CGPoint(x: size.width / 2, y: size.height - 2)
                func point(_ t: Double) -> CGPoint {
                    let a = Double.pi * (1 - t)
                    return CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y - r * CGFloat(sin(a)))
                }
                var base = Path()
                for i in 0...96 {
                    let pt = point(Double(i) / 96)
                    if i == 0 { base.move(to: pt) } else { base.addLine(to: pt) }
                }
                context.stroke(base, with: .color(Ink.line), lineWidth: 1)
                for i in 0..<96 where p.up[i] && p.up[i + 1] {
                    var seg = Path()
                    seg.move(to: point(Double(i) / 96))
                    seg.addLine(to: point(Double(i + 1) / 96))
                    context.stroke(seg, with: .color(Ink.midnight), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                }
                let now = point(p.nowFraction)
                context.fill(Path(ellipseIn: CGRect(x: now.x - 5, y: now.y - 5, width: 10, height: 10)), with: .color(Ink.sun))
            }
            .frame(height: 96)
            .accessibilityHidden(true)
            HStack {
                Text("0:00").font(InkFont.mono(11)).foregroundStyle(Ink.mute)
                Spacer()
                Text(caption(p)).font(InkFont.small(12)).foregroundStyle(Ink.mute)
                Spacer()
                Text("24:00").font(InkFont.mono(11)).foregroundStyle(Ink.mute)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func caption(_ p: DayPlan) -> String {
        let f = Date.FormatStyle(date: .omitted, time: .shortened)
        switch (p.rise, p.set) {
        case let (rise?, set?): return T("today.moonarc.up", rise.formatted(f), set.formatted(f))
        case let (rise?, nil): return T("today.moonarc.rise", rise.formatted(f))
        case let (nil, set?): return T("today.moonarc.set", set.formatted(f))
        default: return p.up.first == true ? T("today.moonarc.all") : T("today.moonarc.none")
        }
    }
}
