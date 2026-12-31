import SwiftUI
import PhotoCore

// „Ergebnis“ in der neuen Gestaltung (`LookVariant.bold`): Jeder Zustand ist ein Klotz über seiner Preisspanne, das Stück steht auf dem,
// der zum Foto passt. Passt das nicht (`Klotzplan` ist `nil`), bleibt es beim Brett (`Wertblock`).

/// Preis, Name und Zeit, die Klötze mit dem Stück und darunter die drei Zustände, alle gleich gut lesbar.
struct Klotzergebnis: View {
    let analysis: AntiqueAnalysis
    let foto: StueckFoto
    let plan: Klotzplan
    /// Gewählter Zustand: `damaged`, `used` oder `very_good`.
    @Binding var stage: String

    var body: some View {
        let hoehe = Klotzmasse.szene(bildschirm: Bildschirm.hoehe)
        return VStack(alignment: .leading, spacing: 0) {
            WertZahl(estimate: Valuation.range(for: analysis, stage: stage), size: Bildschirm.hoehe < 750 ? 48 : 60)
            VStack(alignment: .leading, spacing: 2) {
                Text(analysis.object.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(Valuation.zustandszeile(analysis, stage: stage)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                Text(T("result.hint.short")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
            Klotzszene(foto: foto, plan: plan, masse: Klotzmasse(szene: hoehe), auswahl: $stage).padding(.top, 8)
            SkalaAchse(skala: plan.skala).padding(.top, 4)
            Stufenwahl(stufen: Valuation.stufen(analysis), eigene: Valuation.conditionStage(analysis.condition), auswahl: $stage, gleichwertig: true)
                .padding(.top, 8)
        }
        // Luft zu den runden Knöpfen darüber.
        .padding(.top, Bildschirm.hoehe < 750 ? 6 : 12)
    }
}

/// Die Klötze mit dem Stück. Antippen setzt das Stück auf den Klotz; vorgelesen und gewählt wird mit VoiceOver in der Reihe darunter.
struct Klotzszene: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let foto: StueckFoto
    let plan: Klotzplan
    let masse: Klotzmasse
    @Binding var auswahl: String

    private var gewaehlt: Klotzplan.Klotz? { plan.kloetze.first { $0.id == auswahl } ?? plan.kloetze.first }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                // Der höchste liegt hinten.
                ForEach(plan.kloetze.reversed()) { klotz in
                    Klotzbild(klotz: klotz, masse: masse, an: klotz.id == auswahl)
                }
                if let gewaehlt { stueck(gewaehlt, geo.size.width) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottomLeading)
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { tipp in
                let x: CGFloat = tipp.location.x / max(geo.size.width, 1)
                waehle(plan.treffer(x, hoehe: geo.size.height - tipp.location.y, masse: masse))
            })
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: auswahl)
        }
        .frame(height: masse.szene)
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.brettUnten).frame(height: 1) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("vitrine.photo.a11y"))
    }

    private func stueck(_ klotz: Klotzplan.Klotz, _ breite: CGFloat) -> some View {
        let platz: CGFloat = (klotz.frei.upperBound - klotz.frei.lowerBound) * breite * 0.9
        return StueckAufBrett(foto: foto, stelle: klotz.mitte, brett: false, hoehe: masse.stueck, breite: min(breite * 0.6, 240),
                              waechst: true, standfeld: CGSize(width: platz, height: masse.tiefe))
            .padding(.bottom, masse.stand(klotz.stufe))
            .allowsHitTesting(false)
    }

    private func waehle(_ id: String?) {
        guard let id, id != auswahl else { return }
        Haptics.tick()
        auswahl = id
    }
}

/// Ein Klotz: Oberseite und Vorderseite über seiner Spanne. Gewählt ist er blau, sonst hell mit feinem Rand.
private struct Klotzbild: View {
    let klotz: Klotzplan.Klotz
    let masse: Klotzmasse
    let an: Bool

    var body: some View {
        VStack(spacing: 0) {
            oben.frame(height: masse.tiefe)
            vorn.frame(height: masse.hoehe(klotz.stufe))
        }
    }

    private var oben: some View {
        let form = BrettOben(von: klotz.von, bis: klotz.bis)
        return ZStack {
            form.fill(Inv.brettMitte)
            form.stroke(Inv.brettKante, lineWidth: 1)
            form.fill(LinearGradient(colors: [Inv.glasHinten, Inv.glasVorn], startPoint: .top, endPoint: .bottom)).opacity(an ? 1 : 0)
        }
    }

    private var vorn: some View {
        let form = BrettVorn(von: klotz.von, bis: klotz.bis)
        return ZStack {
            form.fill(LinearGradient(colors: [Inv.brettHinten, Inv.brettMitte], startPoint: .top, endPoint: .bottom))
            form.stroke(Inv.brettUnten, lineWidth: 1)
            form.fill(LinearGradient(colors: [Inv.stamp, Inv.kanteUnten], startPoint: .top, endPoint: .bottom)).opacity(an ? 1 : 0)
        }
    }
}

/// „Noch dieses Foto machen: …“ als Zeile zum Antippen, mit Pfeil wie die anderen Zeilen.
struct Fotozeile: View {
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "camera").font(.system(size: 18, weight: .medium)).foregroundStyle(Inv.ink).accessibilityHidden(true)
            Text(title).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue).accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}
