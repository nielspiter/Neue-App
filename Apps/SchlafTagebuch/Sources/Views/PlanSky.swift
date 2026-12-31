import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) von „Ich“: Schlafplan als Himmel von der Nacht (links) bis zum Morgen (rechts). Ein fertiges Bild
// (`IchTal`, hell und dunkel), davor nur Linie und Sonne. Sie stehen dort, wo Bettzeit und Weckzeit auf der Zeitachse liegen. Die Sonne ist
// immer gleich hoch: Ihre Höhe bedeutet in der App „so gut geschlafen“.

/// Wo Bettzeit und Weckzeit im Bild stehen.
struct PlanSky: Equatable {
    /// Mitte des Punkts „ins Bett“ und der Sonne, von links.
    let dot: CGFloat
    let sun: CGFloat

    static let radius: CGFloat = 34
    /// Stunden von Rand zu Rand.
    static let span = 11.0

    /// Meist 22 bis 9 Uhr. Wer früher oder später schläft, auch am Tag, dessen Zeiten rücken ins Bild.
    static func axisStart(from start: Double, to end: Double) -> Double {
        if start < 4.9 { return start - 0.9 }
        if end > 13.5 { return end - 9.5 }
        return 4
    }

    /// `bedtime` in Minuten ab Mitternacht, `need` = Schlafbedarf in Minuten; dazu 15 Minuten zum Einschlafen.
    static func make(bedtime: Int, need: Int, width: CGFloat) -> PlanSky {
        let evening: Int = ((bedtime - 18 * 60) % 1440 + 1440) % 1440
        let start: Double = Double(evening) / 60
        let end: Double = start + Double(need + 15) / 60
        let low: Double = axisStart(from: start, to: end)
        let left: CGFloat = width * CGFloat((start - low) / span)
        let right: CGFloat = width * CGFloat((end - low) / span)
        return PlanSky(dot: max(Metrics.side + 7, left), sun: min(width - radius - 6, right))
    }
}

/// Kopf von „Ich“: Schlafbedarf groß am Himmel, darunter die Nacht als Linie, die beiden Uhrzeiten auf den dunklen Hügeln. Nach unten
/// läuft das Bild weich in den Grund aus.
struct PlanSkyHead: View {
    let width: CGFloat
    /// Höhe von Statusleiste und Titel.
    let top: CGFloat
    let bedtime: Int
    let wake: Int
    /// Schlafbedarf und Weckzeit, soweit festgelegt.
    let hasNeed: Bool
    let hasWake: Bool
    let need: Int
    let onBed: () -> Void
    let onWake: () -> Void

    @State private var wordsHeight: CGFloat = 0
    @State private var timesHeight: CGFloat = 0

    /// Freier Himmel zwischen Schrift und Horizont: Dort steht die Sonne.
    static let air: CGFloat = 38
    /// Höhe des weichen Übergangs in die Liste.
    static let fade: CGFloat = 44
    /// Die Schrift endet vor dem hellen Teil des Himmels.
    static let wordShare: CGFloat = 0.72

    private var hasPlan: Bool { hasNeed && hasWake }

    private var place: PlanSky? { hasPlan ? PlanSky.make(bedtime: bedtime, need: need, width: width) : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group { if hasPlan { needWords } else { emptyWords } }
                .frame(maxWidth: width * Self.wordShare, alignment: .leading)
                .padding(.leading, Metrics.side)
                .padding(.top, 12)
                .readsHeight($wordsHeight)
            Color.clear.frame(height: Self.air)
            times
                .padding(.horizontal, Metrics.side)
                .padding(.top, 10)
                .readsHeight($timesHeight)
            Color.clear.frame(height: Self.fade)
        }
        .frame(width: width, alignment: .leading)
        .background(alignment: .top) {
            PlanSkyPicture(width: width, bar: top, horizon: top + wordsHeight + Self.air, below: timesHeight, place: place)
                .offset(y: -top)
        }
    }

    // MARK: Schrift

    /// „7½ Stunden“; ab neun Stunden ohne „etwa“, dafür „oder mehr“.
    static func hours(_ need: Int) -> (about: String?, number: String, unit: String) {
        switch need {
        case 420: return (T("me.about"), "7", T("me.hours"))
        case 450: return (T("me.about"), "7½", T("me.hours.half"))
        case 480: return (T("me.about"), "8", T("me.hours"))
        default: return (nil, "9", T("me.hours.more"))
        }
    }

    private var needWords: some View {
        let hours = Self.hours(need)
        return VStack(alignment: .leading, spacing: 0) {
            if let about = hours.about {
                Text(about).font(Typo.scaled(20, weight: .regular, limit: 28))
            }
            HStack(alignment: .lastTextBaseline, spacing: 10) {
                Text(hours.number)
                    .font(Typo.scaled(96, weight: .light, limit: 104))
                    .tracking(-3)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.top, -16)
                    .padding(.bottom, -14)
                Text(hours.unit)
                    .font(Typo.scaled(32, weight: .regular, limit: 36))
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
            .padding(.leading, -3)
            Text(T("me.sleep"))
                .font(Typo.scaled(17, weight: .medium, limit: 26))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color.white)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("plan.need", IntroView.needTitle(need)) + ", " + T("plan.fallasleep"))
    }

    /// Kein Plan, etwa nach „Alle Daten löschen“: keine erfundenen Uhrzeiten, sondern die zwei Angaben, die fehlen.
    private var emptyWords: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("me.noplan")).font(Typo.scaled(30, weight: .semibold, limit: 38))
            Text(T("me.noplan.sub")).font(Typo.scaled(17, weight: .medium, limit: 26))
        }
        .foregroundStyle(Color.white)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
    }

    // MARK: Uhrzeiten

    private var times: some View {
        HStack(alignment: .top, spacing: 16) {
            if hasPlan {
                tile(clock(bedtime), PlanOverview.bedTitle, side: .leading, action: onBed)
            } else {
                tile(hasNeed ? IntroView.needShort(need) : nil, T("profile.need"), side: .leading, action: onBed)
            }
            Spacer(minLength: 0)
            tile(hasWake ? clock(wake) : nil, T("plan.short.wake"), side: .trailing, action: onWake)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func clock(_ minutes: Int) -> String { SleepMath.clockLabel(minutesOfDay: minutes) }

    private func tile(_ value: String?, _ title: String, side: HorizontalAlignment, action: @escaping () -> Void) -> some View {
        // „11:15 PM“ ist zu lang für die große Schrift.
        let isLong: Bool = (value ?? "").count > 5
        return Button(action: action) {
            VStack(alignment: side, spacing: 0) {
                if let value {
                    Text(value)
                        .font(Typo.scaled(isLong ? 32 : 42, weight: .medium, limit: isLong ? 34 : 48))
                        .monospacedDigit()
                }
                HStack(spacing: 6) {
                    Text(title).font(Typo.scaled(16, weight: .semibold, limit: 22))
                    Image(systemName: "chevron.right")
                        .font(Typo.scaled(13, weight: .bold, limit: 18))
                        .accessibilityHidden(true)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(Color.white)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value ?? "")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, action)
    }
}

/// Das Bild: Himmel, Schein und Sonne, davor die Hügel, die sie unten verdecken, zuletzt die Linie der Nacht.
struct PlanSkyPicture: View {
    static let name = "IchTal"
    /// Bildpunkte: Breite, Höhe und der Horizont im Bild. Es ist ein Ausschnitt des Tals (`Valley`), oben um `cut` gekürzt.
    static let size = CGSize(width: 1024, height: 1140)
    static let cut: CGFloat = 208
    static let horizon: CGFloat = Valley.horizon - cut

    let width: CGFloat
    /// Höhe der einfarbigen Leiste, die über dem Bild liegt.
    let bar: CGFloat
    /// Horizont ab der Oberkante des Bildschirms und Platz darunter bis zum weichen Übergang.
    let horizon: CGFloat
    let below: CGFloat
    /// `nil` = noch kein Plan: nur der Himmel.
    let place: PlanSky?
    @Environment(\.pageGround) private var pageGround

    private static let light = Color(hex: 0xFFB95A)
    private var scale: CGFloat { width / Self.size.width }
    private var height: CGFloat { horizon + below + PlanSkyHead.fade }

    var body: some View {
        ZStack(alignment: .topLeading) {
            ground
            photo
            blend
            if let place { sun(at: place.sun) }
            hills
            foot
            fade
            if let place { night(place) }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .clipped()
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Über und unter dem Foto geht seine Randfarbe weiter.
    private var ground: some View {
        VStack(spacing: 0) {
            Palette.planTop.frame(height: max(0, horizon))
            Palette.planFoot
        }
    }

    private var photo: some View {
        Image(Self.name).resizable()
            .frame(width: width, height: Self.size.height * scale)
            .offset(y: horizon - Self.horizon * scale)
    }

    /// Unter der Leiste beginnt der Himmel genau in ihrer Farbe und geht weich in das Bild über. Sonst blieb rechts, wo er zum
    /// Sonnenaufgang hin röter wird, eine Linie stehen.
    private var blend: some View {
        LinearGradient(stops: [.init(color: Palette.planTop, location: 0),
                               .init(color: Palette.planTop.opacity(0.6), location: 0.35),
                               .init(color: Palette.planTop.opacity(0), location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(width: width, height: 90)
            .offset(y: bar)
    }

    /// Dieselben Hügel noch einmal vor der Sonne, mit etwas warmem Licht am Kamm.
    private var hills: some View {
        let full: CGFloat = Valley.photo.height * scale
        return ZStack(alignment: .topLeading) {
            Image(Self.name).resizable()
                .frame(width: width, height: Self.size.height * scale)
                .offset(y: Self.cut * scale)
            if let place { warmth(at: place.sun) }
        }
        .compositingGroup()
        .frame(width: width, height: full, alignment: .topLeading)
        .mask { Image(Valley.hills).resizable().frame(width: width, height: full) }
        .offset(y: horizon - Valley.horizon * scale)
    }

    private func warmth(at x: CGFloat) -> some View {
        let gradient = Gradient(stops: [.init(color: Self.light.opacity(0.36), location: 0),
                                        .init(color: Self.light.opacity(0.12), location: 0.5),
                                        .init(color: Self.light.opacity(0), location: 1)])
        return EllipticalGradient(gradient: gradient, center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(width: 300, height: 84)
            .position(x: x, y: Valley.horizon * scale + 2)
            .blendMode(.screen)
    }

    /// Weicher Rand und Schein: Die Sonne leuchtet im Himmel, statt darauf zu liegen.
    private func sun(at x: CGFloat) -> some View {
        let radius: CGFloat = PlanSky.radius
        let halo = Gradient(stops: [.init(color: Color(hex: 0xFFBE60).opacity(0.75), location: 0),
                                    .init(color: Color(hex: 0xFFB050).opacity(0.42), location: 0.26),
                                    .init(color: Color(hex: 0xFFAA46).opacity(0.13), location: 0.42),
                                    .init(color: Color(hex: 0xFFAA46).opacity(0.04), location: 0.66),
                                    .init(color: Color(hex: 0xFFAA46).opacity(0), location: 1)])
        let disc = Gradient(stops: [.init(color: Color(hex: 0xFFF0C4), location: 0),
                                    .init(color: Color(hex: 0xFFDC8E), location: 0.48),
                                    .init(color: Color(hex: 0xFFC25A), location: 0.84),
                                    .init(color: Color(hex: 0xFFC25A).opacity(0), location: 1)])
        return ZStack {
            RadialGradient(gradient: halo, center: .center, startRadius: 0, endRadius: radius * 4)
                .frame(width: radius * 8, height: radius * 8)
            RadialGradient(gradient: disc, center: .center, startRadius: 0, endRadius: radius * 1.1)
                .frame(width: radius * 2.2, height: radius * 2.2)
        }
        .position(x: x, y: horizon)
    }

    /// Punkt = ins Bett, Linie = die Nacht, sie endet an der Sonne.
    private func night(_ place: PlanSky) -> some View {
        let end: CGFloat = place.sun - PlanSky.radius - 3
        let length: CGFloat = max(0, end - place.dot)
        let colors: [Color] = [Color(hex: 0xA9C2FF), Color(hex: 0xDCD3F2), Color(hex: 0xFFD489)]
        return ZStack(alignment: .topLeading) {
            Capsule().fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                .frame(width: length, height: 4)
                .offset(x: place.dot, y: horizon - 2)
            Circle().fill(Color.white)
                .frame(width: 14, height: 14)
                .offset(x: place.dot - 7, y: horizon - 7)
        }
    }

    /// Die Bäume gehen vorher in eine ruhige Fläche über. Sonst scheinen ihre Spitzen grau durch den Übergang ins Weiße.
    private var foot: some View {
        let depth: CGFloat = min(48, below)
        return VStack(spacing: 0) {
            LinearGradient(colors: [Palette.planFoot.opacity(0), Palette.planFoot], startPoint: .top, endPoint: .bottom)
                .frame(height: depth)
            Palette.planFoot.frame(height: PlanSkyHead.fade)
        }
        .frame(width: width)
        .offset(y: horizon + below - depth)
    }

    /// Weicher als ein gerader Verlauf: Es gibt keine Stelle, an der das Bild aufhört.
    private var fade: some View {
        LinearGradient(stops: [.init(color: pageGround.opacity(0), location: 0),
                               .init(color: pageGround.opacity(0.18), location: 0.3),
                               .init(color: pageGround.opacity(0.74), location: 0.68),
                               .init(color: pageGround, location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(width: width, height: PlanSkyHead.fade + 1)
            .offset(y: horizon + below)
    }
}

/// Hinter der Seite: oben die Farbe des Himmels, unten der Grund. Zu sehen nur, wenn man über den Rand hinaus zieht.
struct PlanSkyGround: View {
    @Environment(\.pageGround) private var pageGround

    var body: some View {
        VStack(spacing: 0) {
            Palette.planTop
            pageGround
        }
        .ignoresSafeArea()
    }
}
