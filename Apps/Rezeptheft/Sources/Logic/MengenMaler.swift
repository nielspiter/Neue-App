import CoreGraphics
import Foundation

/// Zeichnet die Zutaten aus `MengenBild` und das fertige Gericht. Reines CoreGraphics (y nach unten), läuft im Hintergrund.
struct MengenMaler {
    let c: CGContext
    /// Farbe des Grundes, wenn nur Linien gezeichnet werden (kommt erst noch): Jede Fläche verdeckt, was unter ihr liegt, und zeigt ihre Kontur.
    var linien: UInt32?
    /// Stärke des Randes, wenn `linien` gesetzt ist.
    private let rand: Double = 1.5

    init(c: CGContext, linien: UInt32? = nil) {
        self.c = c
        self.linien = linien
    }

    private static let tau = 2 * Double.pi
    static let tinte: UInt32 = 0x111318
    private static let weiss: UInt32 = 0xFFFFFF

    // MARK: Werkzeug

    static func farbe(_ hex: UInt32, _ alpha: Double = 1) -> CGColor {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        return CGColor(srgbRed: red, green: green, blue: blue, alpha: CGFloat(alpha))
    }

    /// Mischt zwei Farben: 0 = erste, 1 = zweite.
    static func mix(_ a: UInt32, _ b: UInt32, _ t: Double) -> UInt32 {
        var out: UInt32 = 0
        for shift: UInt32 in [16, 8, 0] {
            let left = Double((a >> shift) & 0xFF)
            let right = Double((b >> shift) & 0xFF)
            let value = (left * (1 - t) + right * t).rounded()
            out |= UInt32(min(255, max(0, value))) << shift
        }
        return out
    }

    /// Rechteck um eine Mitte.
    private static func kasten(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double) -> CGRect {
        CGRect(x: CGFloat(cx - rx), y: CGFloat(cy - ry), width: CGFloat(rx * 2), height: CGFloat(ry * 2))
    }

    private static func punkt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

    /// Punkt auf einem Kreis.
    private static func pol(_ r: Double, _ angle: Double, _ cx: Double = 0, _ cy: Double = 0) -> CGPoint {
        CGPoint(x: cx + cos(angle) * r, y: cy + sin(angle) * r)
    }

    /// Weiche geschlossene Linie durch alle Punkte.
    private static func glatt(_ p: [CGPoint]) -> CGPath {
        let path = CGMutablePath()
        let n = p.count
        guard n > 2 else { return path }
        path.move(to: p[0])
        for i in 0..<n {
            let a = p[(i - 1 + n) % n], b = p[i], d = p[(i + 1) % n], e = p[(i + 2) % n]
            let first = CGPoint(x: b.x + (d.x - a.x) / 6, y: b.y + (d.y - a.y) / 6)
            let second = CGPoint(x: d.x - (e.x - b.x) / 6, y: d.y - (e.y - b.y) / 6)
            path.addCurve(to: d, control1: first, control2: second)
        }
        path.closeSubpath()
        return path
    }

    /// Von Hand gezogener Kreis: leicht unrund, auf Wunsch mit Ausbuchtungen (Paprika, Apfel).
    private static func rund(_ cx: Double, _ cy: Double, _ r: Double, _ z: Zufall, wob: Double = 0.018, n: Int = 14,
                             lobe: Int = 0, tief: Double = 0, ph: Double = 0) -> CGPath {
        let a0 = z.next() * 6, a1 = z.next() * 6, a2 = z.next() * 6
        var points: [CGPoint] = []
        points.reserveCapacity(n)
        for i in 0..<n {
            let t = Double(i) / Double(n) * tau
            let wave = sin(2 * t + a0) + 0.7 * sin(3 * t + a1) + 0.4 * sin(5 * t + a2)
            var k = 1 + wob * wave
            if lobe > 0 { k += tief * cos(Double(lobe) * (t + ph)) }
            points.append(CGPoint(x: cx + cos(t) * r * k, y: cy + sin(t) * r * k))
        }
        return glatt(points)
    }

    private func voll(_ path: CGPath, _ hex: UInt32, _ alpha: Double = 1) {
        c.setFillColor(Self.farbe(linien ?? hex, alpha))
        c.addPath(path)
        c.fillPath()
        if linien != nil { kontur(path, rand, 0.62) }
    }

    /// Fläche mit Loch.
    private func ring(_ outer: CGPath, _ inner: CGPath, _ hex: UInt32) {
        c.setFillColor(Self.farbe(linien ?? hex))
        c.addPath(outer)
        c.addPath(inner)
        c.fillPath(using: .evenOdd)
        guard linien != nil else { return }
        kontur(outer, rand, 0.62)
        kontur(inner, rand, 0.62)
    }

    private func kontur(_ path: CGPath, _ width: Double, _ alpha: Double) {
        c.setStrokeColor(Self.farbe(Self.tinte, alpha))
        c.setLineWidth(CGFloat(width))
        c.setLineCap(.round)
        c.setLineJoin(.round)
        c.addPath(path)
        c.strokePath()
    }

    private func strich(_ path: CGPath, _ hex: UInt32, _ width: Double, _ alpha: Double = 1) {
        if linien != nil {
            kontur(path, 1, 0.32)
            return
        }
        c.setStrokeColor(Self.farbe(hex, alpha))
        c.setLineWidth(CGFloat(width))
        c.setLineCap(.round)
        c.setLineJoin(.round)
        c.addPath(path)
        c.strokePath()
    }

    private func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ angle: Double, _ hex: UInt32) {
        if linien != nil {
            an(x, y, angle) { kontur(CGPath(ellipseIn: Self.kasten(0, 0, rx, ry), transform: nil), 0.8, 0.4) }
            return
        }
        if angle == 0 {
            c.setFillColor(Self.farbe(hex))
            c.fillEllipse(in: Self.kasten(x, y, rx, ry))
            return
        }
        an(x, y, angle) { voll(CGPath(ellipseIn: Self.kasten(0, 0, rx, ry), transform: nil), hex) }
    }

    private func an(_ x: Double, _ y: Double, _ angle: Double = 0, _ draw: () -> Void) {
        c.saveGState()
        c.translateBy(x: CGFloat(x), y: CGFloat(y))
        if angle != 0 { c.rotate(by: CGFloat(angle)) }
        draw()
        c.restoreGState()
    }

    /// Als Ganzes blass: Überlappendes scheint nicht durch.
    private func blass(_ alpha: Double, in rect: CGRect, _ draw: () -> Void) {
        c.saveGState()
        c.clip(to: rect)
        c.setAlpha(CGFloat(alpha))
        c.beginTransparencyLayer(auxiliaryInfo: nil)
        draw()
        c.endTransparencyLayer()
        c.restoreGState()
    }

    private static func bogen(_ from: CGPoint, _ control: CGPoint, _ to: CGPoint) -> CGPath {
        let path = CGMutablePath()
        path.move(to: from)
        path.addQuadCurve(to: to, control: control)
        return path
    }

    private static func grad(_ degrees: Double) -> Double { degrees * Double.pi / 180 }

    // MARK: Feld

    /// Alle Zutaten im Feld 400 × 310. `step`: Stand beim Kochen (voll, blass, nur Linien).
    /// `leer`: Was noch kommt, fehlt im Haus: ein gestrichelter Platz mit der blassen Zutat darin.
    func feld(_ plan: MengenPlan, zutaten: [RezeptZutat], step: Int? = nil, zonen: [FreieZone] = [], leer: Bool = false) {
        let hell = MengenBild.helleBruehe(zutaten)
        func stand(_ index: Int) -> ZutatStand {
            index < zutaten.count ? MengenBild.stand(zutaten[index], step: step) : .jetzt
        }
        // Gefäße zuerst: Sie dürfen angeschnitten sein und liegen unter allem anderen.
        let fluss = plan.stuecke.filter { Stoff.von($0.form).istFluss }
        let fest = plan.stuecke.filter { !Stoff.von($0.form).istFluss }
        let skizze = MengenMaler(c: c, linien: plan.grund)
        let fehlt: Set<Int> = leer ? Set(zutaten.indices.filter { stand($0) == .kommt }) : []
        let plaetze: [LueckenPlatz] = leer ? plan.plaetze(fehlt: fehlt).filter { fehlt.contains($0.zutat) } : []
        for stueck in fluss + fest {
            let box = Self.kasten(stueck.x, stueck.y, stueck.r * 1.3, stueck.r * 1.3)
            switch stand(stueck.zutat) {
            case .jetzt: an(stueck.x, stueck.y) { zeichne(stueck.form, copy: stueck.copy, r: stueck.r, hell: hell) }
            case .drin: blass(0.3, in: box) { an(stueck.x, stueck.y) { zeichne(stueck.form, copy: stueck.copy, r: stueck.r, hell: hell) } }
            case .kommt where leer:
                let form = umriss(stueck)
                an(stueck.x, stueck.y) {
                    leererPlatz(form, grund: plan.grund) { zeichne(stueck.form, copy: stueck.copy, r: stueck.r, hell: hell) }
                }
            case .kommt: an(stueck.x, stueck.y) { skizze.zeichne(stueck.form, copy: stueck.copy, r: stueck.r) }
            }
        }
        for haufen in plan.streu {
            guard case let .lose(korn, z, _) = Stoff.von(haufen.form).form else { continue }
            let farben = Stoff.von(haufen.form).farben
            let eigen: LueckenPlatz? = plaetze.first { $0.zutat == haufen.zutat }
            var sichtbar: [MengenPlan.Zeichen] = haufen.zeichen.filter { Self.offen($0, z: z, zonen) }
            if eigen == nil {
                // In einem leeren Platz liegt nur, was dort fehlt.
                for platz in plaetze {
                    let weit: Double = platz.r + z + 2
                    sichtbar.removeAll { hypot($0.x - platz.x, $0.y - platz.y) < weit }
                }
            }
            let lose: [MengenPlan.Zeichen] = sichtbar
            let draw: () -> Void = {
                for t in lose {
                    self.an(t.x, t.y, Self.grad(t.turn.rounded(.down))) { self.zeichen(korn, z: z, farben, turn: t.turn) }
                }
            }
            switch stand(haufen.zutat) {
            case .jetzt: draw()
            case .drin: blass(0.3, in: CGRect(x: -40, y: -40, width: MengenBild.breite + 80, height: MengenBild.hoehe + 120), draw)
            case .kommt where leer:
                guard let eigen else { continue }
                let form = CGPath(ellipseIn: Self.kasten(eigen.x, eigen.y, eigen.r, eigen.r), transform: nil)
                leererPlatz(form, grund: plan.grund) { draw() }
            case .kommt:
                for t in sichtbar {
                    an(t.x, t.y, Self.grad(t.turn.rounded(.down))) { zeichen(korn, z: z, farben, turn: t.turn, umriss: true) }
                }
            }
        }
    }

    /// Platz einer fehlenden Zutat: heller Grund, sie selbst blass, ringsum gestrichelt.
    private func leererPlatz(_ form: CGPath, grund: UInt32, _ draw: () -> Void) {
        c.saveGState()
        c.addPath(form)
        c.clip()
        c.setFillColor(Self.farbe(Self.mix(grund, Self.weiss, 0.55)))
        c.fill(form.boundingBoxOfPath)
        blass(0.38, in: form.boundingBoxOfPath, draw)
        c.restoreGState()
        c.saveGState()
        c.setStrokeColor(Self.farbe(Self.tinte))
        c.setLineWidth(2)
        c.setLineDash(phase: 0, lengths: [6.5, 4.5])
        c.addPath(form)
        c.strokePath()
        c.restoreGState()
    }

    /// Umriss eines Stücks um den Nullpunkt: Eckiges so gedreht wie gezeichnet, sonst ein Kreis.
    private func umriss(_ stueck: MengenPlan.Stueck) -> CGPath {
        guard Stoff.von(stueck.form).istBlock else {
            return CGPath(ellipseIn: Self.kasten(0, 0, stueck.r, stueck.r), transform: nil)
        }
        let zufall = Zufall(Self.saat(stueck.form, stueck.copy))
        let form = Self.blockForm(stueck.r, zufall)
        var turn = CGAffineTransform(rotationAngle: CGFloat(Self.blockWinkel(zufall)))
        return form.copy(using: &turn) ?? form
    }

    /// Linie vom Schild zu seiner Zutat mit einem Punkt am Ende, in Punkten.
    func zeiger(_ lage: LueckenSchilder.Lage) {
        let linie = CGMutablePath()
        linie.move(to: lage.von)
        linie.addLine(to: lage.zu)
        kontur(linie, 1.5, 1)
        let x = Double(lage.zu.x), y = Double(lage.zu.y)
        oval(x, y, 5.5, 5.5, 0, Self.weiss)
        oval(x, y, 3.5, 3.5, 0, Self.tinte)
    }

    private static func offen(_ t: MengenPlan.Zeichen, z: Double, _ zonen: [FreieZone]) -> Bool {
        let rand = z + 9
        for zone in zonen {
            let inX = t.x > zone.x - rand && t.x < zone.x + zone.width + rand
            let inY = t.y > zone.y - rand && t.y < zone.y + zone.height + rand
            if inX && inY { return false }
        }
        return true
    }

    private static func saat(_ form: ZutatForm, _ copy: Int) -> UInt32 { Zufall.saat(form.rawValue + String(copy)) }

    // MARK: Einzelne Zutat

    /// Eine Zutat für Listen im Feld −50 … 50: ein Stück, bei Losem eine kleine Handvoll.
    func einzeln(_ form: ZutatForm, copy: Int = 0) {
        let stoff = Stoff.von(form)
        guard case let .lose(korn, z, _) = stoff.form else {
            zeichne(form, copy: copy, r: stoff.istBlock ? 54 : 46)
            return
        }
        let zufall = Zufall(Self.saat(form, copy))
        let (count, size) = Self.handvoll(korn, z)
        for i in 0..<count {
            let t = Double(i) * 2.4
            let q = ((Double(i) + 0.5) / Double(count)).squareRoot() * (korn == .faden ? 12 : 34)
            let turn = zufall.next() * 360
            an(cos(t) * q, sin(t) * q, Self.grad(turn.rounded(.down))) { zeichen(korn, z: size, stoff.farben, turn: turn) }
        }
    }

    private static func handvoll(_ korn: Stoff.Korn, _ z: Double) -> (Int, Double) {
        switch korn {
        case .kugel: return z >= 10 ? (5, 15) : (9, 11)
        case .stange: return (4, 26)
        case .blatt: return z >= 14 ? (4, 22) : (6, 15)
        case .bogen: return (3, 20)
        case .faden: return (6, 34)
        case .wurm: return (9, 13)
        case .korn, .staub, .wuerfel, .span: return (16, 9)
        }
    }

    /// Cremige Brühe für helle Gerichte: Orange passt nicht zu Zitrone und Reis.
    private static let helleBruehe = Stoff(.fluss(.topf), [0xFFF0BF, 0xFFFBE8], grund: 0xFFE873, .weg)

    private func zeichne(_ form: ZutatForm, copy: Int, r: Double, hell: Bool = false) {
        let stoff = hell && form == .bruehe ? Self.helleBruehe : Stoff.von(form)
        zeichne(stoff, r: r, zufall: Zufall(Self.saat(form, copy)))
    }

    private func zeichne(_ stoff: Stoff, r: Double, zufall z: Zufall) {
        let f = stoff.farben
        switch stoff.form {
        case .zitrus: zitrus(r, f, z)
        case .apfel: apfel(r, f, z)
        case .tomate: tomate(r, f, z)
        case .dose: dose(r, f, z)
        case .paprika: paprika(r, f, z)
        case .zwiebel: zwiebel(r, f, z)
        case .zehe: zehe(r, f, z)
        case .scheibe: scheibe(r, f, z)
        case .roeschen: roeschen(r, f, z)
        case .pilz: pilz(r, f, z)
        case .ei: ei(r, f, z)
        case .fluss(let gefaess): fluss(gefaess, r, f, z)
        case .block(let muster): block(muster, r, f, z)
        case .lose: break
        }
    }

    /// Schale, Fleisch, Faser.
    private func zitrus(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        voll(Self.rund(0, 0, r, z), f[0])
        voll(Self.rund(0, 0, r * 0.925, z), Self.weiss)
        let n = 9 + Int(z.next() * 3)
        let cx = (z.next() - 0.5) * r * 0.1
        let cy = (z.next() - 0.5) * r * 0.1
        var weights: [Double] = []
        for _ in 0..<n { weights.append(0.8 + z.next() * 0.45) }
        let sum = weights.reduce(0, +)
        var t = z.next() * Self.tau
        let ro = r * 0.835
        for i in 0..<n {
            let d = weights[i] / sum * Self.tau
            let a = t + 0.055, b = t + d - 0.055
            let m = (a + b) / 2
            let mx = cx * 0.4, my = cy * 0.4
            voll(Self.glatt([
                Self.pol(r * 0.12, m, cx, cy),
                Self.pol(r * 0.5, a + 0.035, cx, cy),
                Self.pol(ro * 0.95, a, mx, my),
                Self.pol(ro, a + d * 0.22),
                Self.pol(ro * 1.005, b - d * 0.22),
                Self.pol(ro * 0.95, b, mx, my),
                Self.pol(r * 0.5, b - 0.035, cx, cy)
            ]), f[1])
            let faser = CGMutablePath()
            let k = max(3, Int((d * 9).rounded()))
            for j in 0..<k {
                let share = (Double(j) + 0.5) / Double(k)
                let u = a + 0.05 + (b - a - 0.1) * share + (z.next() - 0.5) * 0.05
                let r0 = r * (0.3 + z.next() * 0.28)
                let r1 = r * (0.6 + z.next() * 0.17)
                faser.move(to: Self.pol(r0, u, cx, cy))
                faser.addLine(to: Self.pol(r1, u, mx, my))
            }
            strich(faser, f[2], r * 0.022)
            if i % 4 == 1 {
                let kern = Self.pol(r * 0.34, m, cx, cy)
                oval(Double(kern.x), Double(kern.y), r * 0.062, r * 0.03, m, Self.weiss)
            }
            t += d
        }
    }

    /// Haut, Ring, Inneres.
    private func zwiebel(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        voll(Self.rund(0, 0, r, z, wob: 0.025), f[0])
        var q = r * 0.955, ox = 0.0, oy = 0.0
        var i = 0
        while q > r * 0.1 {
            voll(Self.rund(ox, oy, q, z, wob: 0.022), i % 2 == 1 ? f[1] : f[2])
            let haut = i % 2 == 1
            let dick: Double = haut ? 0.026 : 0.1
            let mehr: Double = haut ? 0.016 : 0.045
            q -= r * (dick + z.next() * mehr)
            ox += (z.next() - 0.5) * r * 0.03
            oy += (z.next() - 0.5) * r * 0.03
            i += 1
        }
        voll(Self.rund(ox, oy, r * 0.07, z), f[1])
    }

    /// Haut, Fleisch, Kammer, Kern.
    private func tomate(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        voll(Self.rund(0, 0, r, z, lobe: 5, tief: 0.012), f[0])
        voll(Self.rund(0, 0, r * 0.93, z), f[1])
        let ph = z.next() * 6
        for i in 0..<5 {
            let m = ph + Double(i) / 5 * Self.tau + (z.next() - 0.5) * 0.15
            let w = 0.44 + z.next() * 0.08
            voll(Self.glatt([
                Self.pol(r * 0.24, m),
                Self.pol(r * 0.45, m - w * 0.95),
                Self.pol(r * 0.72, m - w),
                Self.pol(r * 0.8, m),
                Self.pol(r * 0.72, m + w),
                Self.pol(r * 0.45, m + w * 0.95)
            ]), f[2])
            for j in 0..<6 {
                let row = Double(j / 2)
                let side: Double = j % 2 == 1 ? 1 : -1
                let u = m + side * (0.12 + 0.1 * z.next()) * (1 + row * 0.55)
                let k = Self.pol(r * (0.4 + row * 0.13), u)
                oval(Double(k.x), Double(k.y), r * 0.045, r * 0.026, m, f[3])
            }
        }
    }

    /// Dose von oben: Metallrand, darin eine Tomatenscheibe in ihrem Saft.
    private func dose(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        voll(Self.rund(0, 0, r, z, wob: 0.003), 0xC3CCD8)
        voll(Self.rund(0, 0, r * 0.95, z, wob: 0.003), 0xF3F6FA)
        voll(Self.rund(0, 0, r * 0.89, z, wob: 0.003), 0xA9B4C3)
        voll(Self.rund(0, 0, r * 0.85, z, wob: 0.004), 0xD62A1F)
        tomate(r * 0.72, f, z)
    }

    /// Haut, Fleisch, Inneres, Kern.
    private func paprika(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        let lobes = z.next() < 0.5 ? 4 : 3
        let ph = z.next() * 6
        let seed = UInt32(z.next() * 1_000_000_000)
        func wand(_ share: Double, _ tief: Double) -> CGPath {
            Self.rund(0, 0, r * share, Zufall(seed), wob: 0.03, n: 24, lobe: lobes, tief: tief, ph: ph)
        }
        ring(wand(0.9, 0.1), wand(0.72, 0.13), f[0])
        ring(wand(0.8, 0.115), wand(0.71, 0.13), f[1])
        // Rippen sitzen an den Einschnürungen und reichen bis unter die Wand.
        for i in 0..<lobes {
            let m = -ph + (Double(i) + 0.5) / Double(lobes) * Self.tau
            strich(Self.bogen(Self.pol(r * 0.69, m), Self.pol(r * 0.4, m + 0.14), Self.pol(r * 0.16, m + 0.1)), f[1], r * 0.055)
        }
        voll(Self.rund(0, 0, r * 0.19, z, wob: 0.06), f[2])
        for i in 0..<17 {
            let k = Self.pol(r * (0.14 + 0.18 * z.next()), Double(i) * 2.4)
            oval(Double(k.x), Double(k.y), r * 0.04, r * 0.03, Self.grad(Double(i) * 50), f[3])
        }
    }

    /// Haut, Rand, Fleisch, auf Wunsch Kerne.
    private func scheibe(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        voll(Self.rund(0, 0, r, z), f[0])
        voll(Self.rund(0, 0, r * 0.9, z), f[1])
        voll(Self.rund(0, 0, r * 0.84, z), f[2])
        guard f.count > 3 else { return }
        for i in 0..<24 {
            let t = Double(i) / 24 * Self.tau
            let k = Self.pol(r * (0.44 + 0.13 * sin(Double(i) * 2.2)), t + z.next() * 0.1)
            oval(Double(k.x), Double(k.y), r * 0.07, r * 0.03, t, f[3])
        }
    }

    /// Haut, Fleisch, Kern.
    private func apfel(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        voll(Self.rund(0, 0, r, z, wob: 0.022, n: 20, lobe: 5, tief: 0.018), f[0])
        voll(Self.rund(0, 0, r * 0.93, z, wob: 0.022, n: 20, lobe: 5, tief: 0.018), Self.weiss)
        voll(Self.rund(0, 0, r * 0.87, z, wob: 0.022, n: 20, lobe: 5, tief: 0.018), f[1])
        let ph = z.next() * 6
        for i in 0..<5 {
            let m = ph + Double(i) / 5 * Self.tau
            let start = Self.pol(r * 0.09, m), tip = Self.pol(r * 0.45, m)
            let kammer = CGMutablePath()
            kammer.move(to: start)
            kammer.addQuadCurve(to: tip, control: Self.pol(r * 0.25, m - 0.36))
            kammer.addQuadCurve(to: start, control: Self.pol(r * 0.25, m + 0.36))
            kammer.closeSubpath()
            voll(kammer, Self.weiss)
            let k = Self.pol(r * 0.25, m)
            oval(Double(k.x), Double(k.y), r * 0.085, r * 0.045, m, f[2])
        }
    }

    /// Rohes Ei in der Schale: Schale, weicher Schatten, ein paar Sprenkel.
    private func ei(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        func schale(_ k: Double) -> CGPath {
            var points: [CGPoint] = []
            for i in 0..<16 {
                let t = Double(i) / 16 * Self.tau
                let y = -cos(t)
                let b = 0.74 * (1 + 0.1 * y)
                points.append(Self.punkt(sin(t) * r * b * k, y * r * 0.97 * k))
            }
            return Self.glatt(points)
        }
        an(0, 0, Self.grad(z.next() * 360)) {
            voll(schale(1), f[1])
            an(-r * 0.05, -r * 0.035) { voll(schale(0.93), f[0]) }
            for _ in 0..<7 {
                let q = r * (0.15 + 0.42 * z.next())
                let k = Self.pol(q, z.next() * Self.tau, 0, r * 0.1)
                oval(Double(k.x), Double(k.y), r * 0.022, r * 0.022, 0, f[2])
            }
        }
    }

    /// Haut, Ring.
    private func zehe(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        func p(_ x: Double, _ y: Double) -> CGPoint { Self.punkt(x * r, y * r) }
        an(0, 0, Self.grad(z.next() * 360)) {
            let haut = CGMutablePath()
            haut.move(to: p(0, -1))
            haut.addCurve(to: p(0.62, 0.45), control1: p(0.5, -0.75), control2: p(0.74, -0.1))
            haut.addCurve(to: p(-0.56, 0.5), control1: p(0.5, 0.95), control2: p(-0.4, 1))
            haut.addCurve(to: p(0, -1), control1: p(-0.72, -0.05), control2: p(-0.3, -0.7))
            haut.closeSubpath()
            voll(haut, f[0])
            let falte = CGMutablePath()
            falte.move(to: p(0, -0.8))
            falte.addCurve(to: p(0.06, 0.62), control1: p(0.2, -0.4), control2: p(0.18, 0.3))
            falte.addCurve(to: p(0, -0.8), control1: p(-0.1, 0.3), control2: p(-0.1, -0.4))
            falte.closeSubpath()
            voll(falte, f[1])
        }
    }

    /// Haut, Fleisch, Lamelle.
    private func pilz(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        func p(_ x: Double, _ y: Double) -> CGPoint { Self.punkt(x * r, y * r) }
        an(0, 0, Self.grad(z.next() * 60 - 30)) {
            let hut = CGMutablePath()
            hut.move(to: p(-0.95, 0.02))
            hut.addCurve(to: p(0.95, 0.02), control1: p(-0.95, -0.95), control2: p(0.95, -0.95))
            hut.addCurve(to: p(0.27, 0.2), control1: p(0.95, 0.3), control2: p(0.4, 0.22))
            hut.addCurve(to: p(0.26, 0.85), control1: p(0.24, 0.5), control2: p(0.3, 0.7))
            hut.addCurve(to: p(-0.26, 0.85), control1: p(0.1, 0.95), control2: p(-0.1, 0.95))
            hut.addCurve(to: p(-0.27, 0.2), control1: p(-0.3, 0.7), control2: p(-0.24, 0.5))
            hut.addCurve(to: p(-0.95, 0.02), control1: p(-0.4, 0.22), control2: p(-0.95, 0.3))
            hut.closeSubpath()
            voll(hut, f[1])
            strich(hut, f[0], r * 0.07)
            strich(Self.bogen(p(-0.62, 0.02), p(0, -0.34), p(0.62, 0.02)), f[2], r * 0.09)
        }
    }

    /// Farbe, helle Tupfen, Stiel.
    private func roeschen(_ r: Double, _ f: [UInt32], _ z: Zufall) {
        func p(_ x: Double, _ y: Double) -> CGPoint { Self.punkt(x * r, y * r) }
        let stiel = CGMutablePath()
        stiel.move(to: p(-0.2, 0.1))
        stiel.addLine(to: p(-0.26, 0.92))
        stiel.addQuadCurve(to: p(0.26, 0.92), control: p(0, 1.02))
        stiel.addLine(to: p(0.2, 0.1))
        stiel.closeSubpath()
        voll(stiel, f[2])
        let koepfe: [(x: Double, y: Double, r: Double)] = [
            (-0.52, 0.12, 0.36), (0.52, 0.12, 0.36), (-0.36, -0.36, 0.4), (0.36, -0.36, 0.4), (0, -0.08, 0.46), (0, -0.55, 0.36)
        ]
        for kopf in koepfe { voll(Self.rund(kopf.x * r, kopf.y * r, kopf.r * r, z, wob: 0.05), f[0]) }
        for i in 0..<20 {
            let kopf = koepfe[i % koepfe.count]
            let q = kopf.r * r * 0.7 * z.next().squareRoot()
            let k = Self.pol(q, z.next() * Self.tau, kopf.x * r, kopf.y * r)
            oval(Double(k.x), Double(k.y), r * 0.07, r * 0.06, 0, f[1])
        }
    }

    /// Flüssiges von oben: Topf mit Griffen, Glas oder Schale. Farbe, Augen.
    private func fluss(_ gefaess: Stoff.Gefaess, _ r: Double, _ f: [UInt32], _ z: Zufall) {
        let topf = gefaess == .topf
        switch gefaess {
        case .topf:
            for angle in [-0.5, -0.5 + Double.pi] {
                let k = Self.pol(r * 0.97, angle)
                an(Double(k.x), Double(k.y), angle) {
                    let griff = Self.kasten(0, 0, r * 0.105, r * 0.2)
                    voll(CGPath(roundedRect: griff, cornerWidth: CGFloat(r * 0.09), cornerHeight: CGFloat(r * 0.09), transform: nil), 0x3A4353)
                }
            }
            voll(Self.rund(0, 0, r, z, wob: 0.002), 0x3A4353)
            voll(Self.rund(0, 0, r * 0.955, z, wob: 0.002), 0x8C99AC)
            voll(Self.rund(0, 0, r * 0.92, z, wob: 0.003), f[0])
        case .glas:
            voll(Self.rund(0, 0, r, z, wob: 0.002), Self.weiss)
            voll(Self.rund(0, 0, r * 0.93, z, wob: 0.002), 0xDDE9F2)
            voll(Self.rund(0, 0, r * 0.86, z, wob: 0.004), f[0])
        case .schale:
            voll(Self.rund(0, 0, r, z, wob: 0.002), 0xDCE4EF)
            voll(Self.rund(0, 0, r * 0.94, z, wob: 0.002), Self.weiss)
            voll(Self.rund(0, 0, r * 0.8, z, wob: 0.004), f[0])
        }
        for _ in 0..<(topf ? 26 : 5) {
            let t = z.next() * Self.tau
            let nah: Double = topf ? 0.62 : 0.3
            let breit: Double = topf ? 0.24 : 0.3
            let q = r * (nah + breit * z.next())
            let size = r * (0.014 + 0.034 * z.next())
            let k = Self.pol(q, t)
            oval(Double(k.x), Double(k.y), size, size, 0, f[1])
        }
        let glanz = CGMutablePath()
        glanz.addArc(center: .zero, radius: CGFloat(r * 0.74), startAngle: 3.5, endAngle: 4.35, clockwise: false)
        strich(glanz, f[1], r * 0.035)
    }

    /// Farbe, Zeichnung.
    private func block(_ muster: Stoff.Muster, _ r: Double, _ f: [UInt32], _ z: Zufall) {
        let w = r * 1.5, h = r * 1.02
        let form = Self.blockForm(r, z)
        an(0, 0, Self.blockWinkel(z)) {
            voll(form, f[0])
            strich(form, f[0], r * 0.08)
            zeichnung(muster, w: w, h: h, r: r, form: form, f, z)
        }
    }

    private static func blockWinkel(_ z: Zufall) -> Double { grad(z.next() * 50 - 25) }

    private static func blockForm(_ r: Double, _ z: Zufall) -> CGPath {
        let w = r * 1.5, h = r * 1.02
        func rand() -> Double { (z.next() - 0.5) * r * 0.06 }
        let ecken: [(Double, Double)] = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
        let form = CGMutablePath()
        for (index, ecke) in ecken.enumerated() {
            let dx = rand(), dy = rand()
            let point = punkt(ecke.0 + dx, ecke.1 + dy)
            if index == 0 { form.move(to: point) } else { form.addLine(to: point) }
        }
        form.closeSubpath()
        return form
    }

    private func zeichnung(_ muster: Stoff.Muster, w: Double, h: Double, r: Double, form: CGPath, _ f: [UInt32], _ z: Zufall) {
        guard f.count > 1 else { return }
        func linie(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ breit: Double, _ bug: Double = 0) {
            let mitte = Self.punkt((x0 + x1) / 2 + bug, (y0 + y1) / 2)
            strich(Self.bogen(Self.punkt(x0, y0), mitte, Self.punkt(x1, y1)), f[1], breit)
        }
        switch muster {
        case .schnitt:
            linie(w * 0.2, -h * 0.5, w * 0.22, h * 0.5, r * 0.05)
            linie(w * 0.36, -h * 0.5, w * 0.38, h * 0.5, r * 0.05)
        case .loch:
            for _ in 0..<22 {
                let x = (z.next() - 0.5) * w * 0.86, y = (z.next() - 0.5) * h * 0.8
                voll(Self.rund(x, y, r * (0.025 + z.next() * 0.05), z, wob: 0.09), f[1])
            }
        case .rund:
            for i in 0..<7 {
                let y = (z.next() - 0.5) * h * 0.62
                voll(Self.rund(w * (-0.36 + 0.12 * Double(i)), y, r * (0.06 + z.next() * 0.07), z, wob: 0.03), f[1])
            }
        case .faser:
            for i in 0..<5 {
                let y = h * (-0.34 + Double(i) * 0.17)
                let left = -w * 0.4 + z.next() * w * 0.2
                linie(left, y, w * 0.2 + z.next() * w * 0.2, y, r * 0.035)
            }
        case .kruste:
            strich(form, f[1], r * 0.11)
            for _ in 0..<14 {
                let x = (z.next() - 0.5) * w * 0.78, y = (z.next() - 0.5) * h * 0.7
                oval(x, y, r * 0.035, r * 0.025, Self.grad(z.next() * 180), 0xD99A45)
            }
        case .riegel:
            for x in [0, -0.25, 0.25] { linie(w * x, -h * 0.5, w * x, h * 0.5, r * 0.05) }
            linie(-w * 0.5, 0, w * 0.5, 0, r * 0.05)
        case .streif:
            for i in 0..<3 {
                let y = h * (-0.28 + Double(i) * 0.28)
                linie(-w * 0.48, y, w * 0.48, y + (z.next() - 0.5) * r * 0.06, r * (0.07 + 0.04 * Double(i % 2)))
            }
        case .lamelle:
            for i in 0..<5 {
                let x = w * (-0.36 + Double(i) * 0.18)
                linie(x, -h * 0.46, x, h * 0.46, r * 0.045, r * 0.2)
            }
        case .fett:
            linie(-w * 0.4, -h * 0.12, w * 0.02, h * 0.1, r * 0.05, r * 0.1)
            linie(w * 0.08, -h * 0.34, w * 0.38, -h * 0.1, r * 0.05, -r * 0.08)
            linie(-w * 0.1, h * 0.36, w * 0.32, h * 0.24, r * 0.04)
        case .glatt: break
        }
    }

    // MARK: Loses

    /// Ein Zeichen (Korn, Blatt, Nudel …) um den Nullpunkt. `umriss`: kommt erst noch, nur die Kontur.
    private func zeichen(_ korn: Stoff.Korn, z: Double, _ f: [UInt32], turn: Double, umriss: Bool = false) {
        func p(_ x: Double, _ y: Double) -> CGPoint { Self.punkt(x * z, y * z) }
        func fuelle(_ path: CGPath, _ hex: UInt32) {
            if umriss { strich(path, Self.tinte, 0.9, 0.6) } else { voll(path, hex) }
        }
        func ziehe(_ path: CGPath, _ hex: UInt32, _ width: Double) {
            if umriss { strich(path, Self.tinte, 1.1, 0.6) } else { strich(path, hex, width) }
        }
        func teil(_ n: Double) -> Double { turn.truncatingRemainder(dividingBy: n) }
        let zwei = f.count > 1 ? f[1] : f[0]
        switch korn {
        case .korn:
            let path = CGMutablePath()
            path.move(to: p(-1, 0))
            path.addQuadCurve(to: p(0.35, -0.42), control: p(-0.6, -0.52))
            path.addQuadCurve(to: p(1, 0.05), control: p(1.05, -0.3))
            path.addQuadCurve(to: p(-0.3, 0.4), control: p(0.5, 0.5))
            path.addQuadCurve(to: p(-1, 0), control: p(-0.95, 0.3))
            path.closeSubpath()
            fuelle(path, f[0])
        case .staub:
            let q = 0.3 + teil(40) / 90
            fuelle(CGPath(ellipseIn: Self.kasten(0, 0, z * q, z * q), transform: nil), f[0])
        case .wuerfel:
            fuelle(CGPath(rect: Self.kasten(0, 0, z * 0.5, z * 0.5), transform: nil), f[0])
        case .span:
            ziehe(Self.bogen(p(-1, 0.2), p(0, -(0.3 + teil(50) / 70)), p(1, 0.15)), f[0], z * 0.42)
        case .faden:
            let path = CGMutablePath()
            path.move(to: p(-1, 0))
            path.addCurve(to: p(1, -0.1), control1: p(-0.4, -(0.2 + teil(50) / 70)), control2: p(0.3, 0.5))
            ziehe(path, f[0], z * 0.13)
        case .stange:
            let rect = Self.kasten(0, 0, z, z * 0.2)
            fuelle(CGPath(roundedRect: rect, cornerWidth: CGFloat(z * 0.1), cornerHeight: CGFloat(z * 0.1), transform: nil), f[0])
        case .blatt:
            let path = CGMutablePath()
            path.move(to: p(-1, 0))
            path.addQuadCurve(to: p(1, 0), control: p(-0.2, -0.8))
            path.addQuadCurve(to: p(-1, 0), control: p(-0.2, 0.8))
            path.closeSubpath()
            fuelle(path, f[0])
        case .kugel:
            fuelle(CGPath(ellipseIn: Self.kasten(0, 0, z, z * 0.8), transform: nil), f[0])
            if !umriss { oval(z * 0.45, 0, z * 0.3, z * 0.3, 0, zwei) }
        case .wurm:
            let bauch = 0.4 + teil(30) / 60
            let path = CGMutablePath()
            path.move(to: p(-1, 0))
            path.addQuadCurve(to: p(0, 0), control: p(-0.3, bauch))
            path.addQuadCurve(to: p(1, 0), control: p(0.3, -bauch))
            ziehe(path, teil(3) < 1 ? zwei : f[0], z * 0.62)
        case .bogen:
            let path = CGMutablePath()
            path.move(to: p(-0.8, 0.5))
            path.addQuadCurve(to: p(0.3, -0.6), control: p(-0.7, -0.9))
            path.addQuadCurve(to: p(0.6, 0.4), control: p(1, -0.3))
            ziehe(path, f[0], z * 0.55)
            if !umriss { strich(Self.bogen(p(-0.72, 0.1), p(-0.5, -0.6), p(0.25, -0.52)), zwei, z * 0.13) }
        }
    }

    // MARK: Fertiges Gericht

    /// Das Gericht auf einem weißen Teller, aus den Mengen gerechnet. Mitte im Nullpunkt, Tellerradius `radius`.
    func gericht(_ list: [RezeptZutat], radius R0: Double) {
        let zufall = Zufall(Zufall.saat(list.map(\.form.rawValue).joined(separator: ",") + "g"))
        let grund = MengenBild.grund(list)
        // Teller mit weichem Schatten in der Farbe des Grundes.
        let schatten = Self.kasten(0, R0 * 0.045, R0 * 1.02, R0 * 1.02)
        voll(CGPath(ellipseIn: schatten, transform: nil), Self.mix(grund, Self.tinte, 0.16), 0.45)
        voll(Self.rund(0, 0, R0, zufall, wob: 0.0015), Self.weiss)
        voll(Self.rund(0, 0, R0 * 0.86, zufall, wob: 0.0015), 0xE9EEF5)
        voll(Self.rund(0, 0, R0 * 0.845, zufall, wob: 0.0015), 0xF8FAFD)
        switch MengenBild.gericht(list) {
        case .gebaeck: gebaeck(list, R0, zufall)
        case .suppe: teller(list, R0, zufall, suppe: true)
        case .teller: teller(list, R0, zufall, suppe: false)
        }
    }

    /// Lose Zeichen auf einer runden Fläche.
    private func streuen(_ korn: Stoff.Korn, z: Double, _ f: [UInt32], count: Int, radius: Double, dicht: Double = 1, _ zufall: Zufall) {
        guard count > 0, radius > 0 else { return }
        var gitter = Gitter()
        let abstand = z * MengenBild.abstand(korn) * dicht
        var done = 0, tries = 0
        while done < count && tries < count * 40 {
            tries += 1
            let u = zufall.next() * Self.tau
            let q = zufall.next().squareRoot() * radius
            let x = cos(u) * q, y = sin(u) * q
            if gitter.nah(x, y, z: z, abstand: abstand) { continue }
            gitter.neu(Gitter.Punkt(x: x, y: y, z: z, abstand: abstand))
            let turn = zufall.next() * 360
            an(x, y, Self.grad(turn.rounded(.down))) { zeichen(korn, z: z, f, turn: turn) }
            done += 1
        }
    }

    private struct Fleck {
        var x: Double
        var y: Double
        var r: Double
        var kosten: Double
    }

    /// Platz für ein Stück auf dem Teller: möglichst frei, eher zur Mitte.
    private func platz(_ r: Double, _ radius: Double, dicht: Double, _ belegt: inout [Fleck], _ zufall: Zufall) -> Fleck {
        var best = Fleck(x: 0, y: 0, r: r, kosten: .infinity)
        for _ in 0..<160 {
            let u = zufall.next() * Self.tau
            let q = zufall.next().squareRoot() * max(0, radius - r)
            let x = cos(u) * q, y = sin(u) * q
            var cost = q * 0.02
            for d in belegt {
                let dx = x - d.x, dy = y - d.y
                cost += max(0, (r + d.r) * dicht - (dx * dx + dy * dy).squareRoot()) * 4
            }
            if cost < best.kosten { best = Fleck(x: x, y: y, r: r, kosten: cost) }
        }
        belegt.append(best)
        return best
    }

    /// Eine halbe Zitrusscheibe, wie sie auf einem fertigen Teller liegt.
    private func halb(_ form: ZutatForm, _ copy: Int, x: Double, y: Double, r: Double, turn: Double) {
        an(x, y, Self.grad(turn)) {
            c.saveGState()
            c.clip(to: Self.kasten(0, -r * 0.55, r * 1.2, r * 0.65))
            let stoff = Stoff.von(form)
            zeichne(stoff, r: r, zufall: Zufall(Zufall.saat(form.rawValue + "h" + String(copy))))
            c.restoreGState()
            let kante = CGMutablePath()
            kante.move(to: Self.punkt(-r * 0.97, r * 0.1))
            kante.addLine(to: Self.punkt(r * 0.97, r * 0.1))
            strich(kante, Self.weiss, r * 0.05)
        }
    }

    private func gebaeck(_ list: [RezeptZutat], _ R0: Double, _ zufall: Zufall) {
        let suess = list.contains { $0.form == .zucker || $0.form == .honig }
        voll(Self.rund(0, 0, R0 * 0.80, zufall, wob: 0.006), 0xB9671F)
        voll(Self.rund(0, 0, R0 * 0.775, zufall, wob: 0.006), 0xE9A04A)
        voll(Self.rund(0, 0, R0 * 0.69, zufall, wob: 0.008), suess ? 0xFFD98A : 0xF2BE70)
        let belag = list.filter { Stoff.von($0.form).rolle == .stueck && Stoff.von($0.form).form != .zitrus }
            .max { $0.grams < $1.grams }
        if let belag {
            let stoff = Stoff.von(belag.form)
            if case let .lose(korn, z, je) = stoff.form {
                streuen(korn, z: z * 1.1, stoff.farben, count: Int(min(60, belag.grams / je)), radius: R0 * 0.6, zufall)
            } else {
                spalten(stoff, R0)
            }
        } else {
            // Einfaches Gebäck: drei Einschnitte.
            for k in [-1.0, 0, 1] {
                let shift = k * R0 * 0.05, row = k * R0 * 0.27
                let from = Self.punkt(-R0 * 0.42 + shift, row + R0 * 0.08)
                let to = Self.punkt(R0 * 0.42 + shift, row - R0 * 0.02)
                strich(Self.bogen(from, Self.punkt(0, row - R0 * 0.12), to), 0xFFE3AE, R0 * 0.055)
            }
        }
        if let zitrus = list.first(where: { Stoff.von($0.form).form == .zitrus }) {
            halb(zitrus.form, 1, x: 0, y: 0, r: R0 * 0.2, turn: 20)
        }
        if let staub = list.first(where: { $0.form == .zimt || $0.form == .schokolade }) {
            streuen(.staub, z: 4.4, [staub.form == .zimt ? 0xA4481F : 0x4A2418], count: 70, radius: R0 * 0.6, zufall)
        }
        if suess { streuen(.staub, z: 4, [Self.weiss], count: 90, radius: R0 * 0.72, zufall) }
        for zutat in list where Stoff.von(zutat.form).rolle == .oben {
            let stoff = Stoff.von(zutat.form)
            if case let .lose(korn, z, _) = stoff.form { streuen(korn, z: z, stoff.farben, count: 14, radius: R0 * 0.5, zufall) }
        }
    }

    /// Obstspalten im Kranz.
    private func spalten(_ stoff: Stoff, _ R0: Double) {
        let r = R0 * 0.2
        let fleisch: UInt32
        switch stoff.form {
        case .apfel, .tomate, .dose, .paprika, .pilz, .zwiebel: fleisch = stoff.farben[1]
        case .scheibe: fleisch = stoff.farben[2]
        default: fleisch = stoff.farben[0]
        }
        let innen = Self.mix(fleisch, 0xFFD98A, 0.12)
        let aussen = Self.mix(stoff.farben[0], 0xB9671F, 0.15)
        let kraenze: [(count: Int, weit: Double, start: Double)] = [(12, 0.5, 0), (6, 0.23, 0.3)]
        let spalte = CGMutablePath()
        spalte.move(to: Self.punkt(-r, r * 0.25))
        spalte.addQuadCurve(to: Self.punkt(r, r * 0.25), control: Self.punkt(0, -r * 1.35))
        spalte.addQuadCurve(to: Self.punkt(-r, r * 0.25), control: Self.punkt(0, r * 0.35))
        spalte.closeSubpath()
        for kranz in kraenze {
            for k in 0..<kranz.count {
                let u = kranz.start + Double(k) / Double(kranz.count) * Self.tau
                an(cos(u) * R0 * kranz.weit, sin(u) * R0 * kranz.weit, u + Double.pi / 2) {
                    voll(spalte, innen)
                    strich(spalte, aussen, r * 0.1)
                }
            }
        }
    }

    private func teller(_ list: [RezeptZutat], _ R0: Double, _ zufall: Zufall, suppe: Bool) {
        func stoff(_ zutat: RezeptZutat) -> Stoff { Stoff.von(zutat.form) }
        let tomaten: Set<ZutatForm> = [.tomate, .dose]
        let stuecke = list.filter { stoff($0).rolle == .stueck }
        let schwer = stuecke.reduce(0.0) { $0 + $1.grams }
        // Oliven sind nur dann der Teller, wenn sonst nichts Schwereres da ist (Tapenade), sonst liegen sie obenauf.
        func istKorn(_ zutat: RezeptZutat) -> Bool { stoff(zutat).rolle == .korn && (zutat.form != .olive || zutat.grams >= schwer) }
        let koerner = list.enumerated().filter { istKorn($0.element) }
            .sorted { $0.element.grams == $1.element.grams ? $0.offset < $1.offset : $0.element.grams > $1.element.grams }
            .map(\.element)
        let oben = list.filter { stoff($0).rolle == .oben || (stoff($0).rolle == .korn && !istKorn($0)) }
        let eier = list.filter { stoff($0).rolle == .ei }
        let zitrus = stuecke.first { stoff($0).form == .zitrus }
        let rest = stuecke.filter { stoff($0).form != .zitrus }
        let rot = list.filter { tomaten.contains($0.form) }.reduce(0.0) { $0 + $1.grams }
        let andere = rest.filter { !tomaten.contains($0.form) }.reduce(0.0) { $0 + $1.grams }
        let sosse = rot >= 250 && rot >= andere * 0.9
        let ro = R0 * 0.79
        let innen = ro * 0.93

        // Boden: Brühe, Körner in ihrer Soße, Tomatensoße oder ein goldener Grund.
        if suppe {
            let fluessig = list.filter { stoff($0).istFluss }.max { $0.grams < $1.grams }
            let farbe = fluessig.map { stoff($0).farben[0] } ?? 0xFFC65A
            let boden: UInt32 = sosse ? 0xE8472B : (farbe == Self.weiss ? 0xFFF3D2 : Self.mix(farbe, 0xFFC65A, 0.35))
            voll(Self.rund(0, 0, ro, zufall, wob: 0.002), Self.mix(boden, Self.tinte, 0.12))
            voll(Self.rund(0, 0, ro * 0.975, zufall, wob: 0.002), boden)
        } else if let korn = koerner.first {
            let olive = korn.form == .olive
            var farbe: UInt32 = sosse ? 0xFF9B5E : 0xFFE08A
            if let titel = MengenBild.hauptzutat(list), stoff(titel).form == .zitrus { farbe = stoff(titel).farben[1] }
            let boden: UInt32 = olive ? 0x453C63 : Self.mix(farbe, stoff(korn).farben[0], 0.18)
            voll(Self.rund(0, 0, ro, zufall, wob: 0.028, n: 18), Self.mix(boden, olive ? Self.tinte : 0xC77A00, 0.2))
            voll(Self.rund(0, 0, ro * 0.975, zufall, wob: 0.028, n: 18), boden)
        } else if sosse {
            voll(Self.rund(0, 0, ro, zufall, wob: 0.02, n: 18), 0xC22E18)
            voll(Self.rund(0, 0, ro * 0.96, zufall, wob: 0.02, n: 18), 0xE8472B)
        } else {
            voll(Self.rund(0, 0, ro * 0.97, zufall, wob: 0.03, n: 18), 0xFFE07A)
        }

        // Körner dicht an dicht, in der Suppe nur wenige.
        for (index, zutat) in koerner.enumerated() {
            guard case let .lose(korn, z, je) = stoff(zutat).form else { continue }
            let faden = korn == .faden
            let size = z * (faden ? 1.5 : 1.28)
            let most: Double = suppe ? 60 : (faden ? 130 : (index > 0 ? 90 : 460))
            let count = Int(min(most, max(12, zutat.grams / je * 1.4)))
            streuen(korn, z: size, stoff(zutat).farben, count: count, radius: faden ? innen - size * 0.75 : innen,
                    dicht: suppe ? 1.6 : (faden ? 0.55 : 0.98), zufall)
        }
        if sosse && !suppe {
            if koerner.isEmpty {
                streuen(.staub, z: 8, [0xFF7A55], count: 110, radius: ro * 0.88, zufall)
            } else {
                voll(Self.rund(0, 0, ro * 0.56, zufall, wob: 0.05, n: 16), 0xD8361F)
                streuen(.staub, z: 7, [0xFF7A55], count: 60, radius: ro * 0.5, zufall)
            }
        }

        // Stücke: kleiner geschnitten, dafür mehrere, bis der Teller gefüllt ist. Eier sind jetzt gegart.
        var belegt: [Fleck] = []
        for zutat in eier {
            let count = min(6, MengenBild.anzahl(zutat))
            let r = R0 * (count > 4 ? 0.15 : 0.185)
            for k in 0..<count {
                let u = Double(k) / Double(count) * Self.tau + 0.6
                let weit = count == 1 ? 0 : ro * 0.52
                let fleck = Fleck(x: cos(u) * weit, y: sin(u) * weit, r: r, kosten: 0)
                belegt.append(fleck)
                an(fleck.x, fleck.y) {
                    voll(Self.rund(0, 0, r, zufall, wob: 0.05, n: 16), Self.weiss)
                    voll(Self.rund(0, 0, r * 0.46, zufall, wob: 0.01), 0xFFAE1A)
                    voll(Self.rund(-r * 0.12, -r * 0.12, r * 0.13, zufall), 0xFFD978)
                }
            }
        }
        let blank = koerner.isEmpty && !sosse && !suppe
        let sum = max(1, rest.reduce(0.0) { $0 + (stoff($1).istLose ? 0 : $1.grams) })
        for zutat in rest where !(sosse && tomaten.contains(zutat.form)) {
            if case let .lose(korn, z, je) = stoff(zutat).form {
                let count = Int(min(suppe ? 40 : 90, zutat.grams / je))
                streuen(korn, z: z, stoff(zutat).farben, count: count, radius: koerner.isEmpty ? ro * 0.9 : ro * 0.55, zufall)
                continue
            }
            let form: ZutatForm = zutat.form == .dose ? .tomate : zutat.form
            let r = R0 * (blank ? 0.185 : 0.145)
            let fuell: Double = blank ? 1.15 : 0.16
            let anteil = zutat.grams / sum
            let share = fuell * ro * ro * anteil / (r * r)
            let count = min(blank ? 16 : 9, max(2, Int(min(99, share.rounded()))))
            for k in 0..<count {
                let fleck = platz(r, ro * (blank ? 1.02 : 0.97), dicht: blank ? 0.86 : 1.02, &belegt, zufall)
                if fleck.kosten > r * (blank ? 1.5 : 2.2) {
                    belegt.removeLast()
                    continue
                }
                an(fleck.x, fleck.y, zufall.next() * Self.tau) { zeichne(form, copy: k, r: r) }
            }
        }

        // Obenauf: Käse und Kräuter gestreut, zuletzt zwei halbe Zitrusscheiben.
        for zutat in oben {
            let art = stoff(zutat)
            if case let .lose(korn, z, je) = art.form {
                let count = Int(min(koerner.isEmpty ? 34 : 60, max(8, zutat.grams / je)))
                streuen(korn, z: z * 1.15, art.farben, count: count, radius: ro * 0.7, zufall)
            } else {
                let count = min(9, max(4, Int(min(99, (zutat.grams / 22).rounded()))))
                for k in 0..<count {
                    let fleck = platz(R0 * 0.075, ro * 0.75, dicht: 0.9, &belegt, zufall)
                    an(fleck.x, fleck.y, zufall.next() * Self.tau) { zeichne(zutat.form, copy: k, r: R0 * 0.082) }
                }
            }
        }
        if let zitrus {
            let r = R0 * 0.27
            halb(zitrus.form, 0, x: -0.2 * R0 * 1.02, y: -0.44 * R0 + r * 0.35, r: r, turn: -14)
            halb(zitrus.form, 1, x: 0.22 * R0 * 1.02, y: -0.38 * R0 + r * 0.35, r: r, turn: 16)
        }
    }
}
