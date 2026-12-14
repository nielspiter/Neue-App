import SwiftUI

/// WLAN-Prüfung als Prüfprotokoll: Name + Prüfzeit, gerahmte Tabelle „Prüfpunkt und Befund | Aussage“ mit fünf Zeilen,
/// Urteil als gerahmtes Feld, darunter der Wippschalter. Wird von „Unterwegs“ aus geöffnet.
struct WLANAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    let zeigeBezahlseite: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                if daten.pruefungLaeuft {
                    HStack(spacing: HTStyle.Mass.eng) {
                        ProgressView()
                        Text(T("check.running")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.text)
                    }
                    .frame(minHeight: HTStyle.Mass.minZiel)
                    .padding(.horizontal, HTStyle.Mass.rand)
                    .padding(.top, HTStyle.Mass.abstand)
                } else if let befund = daten.letzterBefund {
                    protokoll(befund)
                        .padding(.horizontal, HTStyle.Mass.randFeld)
                        .padding(.top, 18)
                    urteil(befund)
                        .padding(.horizontal, HTStyle.Mass.randFeld)
                        .padding(.top, HTStyle.Mass.abstand)
                    vertrauenZeile(befund)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.eng)
                } else {
                    Text(T("check.intro"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, HTStyle.Mass.rand)
                        .padding(.top, HTStyle.Mass.abstand)
                }

                Button(daten.letzterBefund == nil ? T("check.start") : T("check.again")) {
                    Task { await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus) }
                }
                .buttonStyle(HTNebenKnopf())
                .disabled(daten.pruefungLaeuft)
                .padding(.horizontal, HTStyle.Mass.randFeld)
                .padding(.top, HTStyle.Mass.abstand)

                Abschnitt(titel: T("check.how")) {
                    erklaerung("check.how.enc")
                    erklaerung("check.how.portal")
                    erklaerung("check.how.home")
                    erklaerung("check.how.name")
                }
                .padding(.horizontal, HTStyle.Mass.rand)
            }
            .padding(.bottom, HTStyle.Mass.abstand)
        }
        .background(HTStyle.Farbe.grund)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            TunnelWippe(zeigeEinrichten: zeigeEinrichten)
                .padding(.horizontal, HTStyle.Mass.randFeld)
                .padding(.top, 6)
                .padding(.bottom, 12)
                .background(HTStyle.Farbe.grund)
        }
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(HTStyle.Farbe.grund, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Kopf

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(daten.letzterBefund?.name ?? T("check.unknownNetwork"))
                .font(HTStyle.Schrift.titelGross)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let zeit = daten.letztePruefung {
                Text(T("check.time", zeit.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale))))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
            } else {
                Text(T("check.title"))
                    .font(HTStyle.Schrift.zeile)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
        }
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.top, 6)
    }

    // MARK: Protokoll

    private func protokoll(_ befund: WLANBefund) -> some View {
        let z = WLANBewertung.zeugnis(befund)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("check.table.point"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(T("check.table.origin"))
                    .frame(width: 92, alignment: .leading)
            }
            .font(HTStyle.Schrift.miniStark)
            .foregroundStyle(HTStyle.Farbe.leise)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .accessibilityHidden(true)
            Rectangle().fill(HTStyle.Farbe.linie).frame(height: HTStyle.Mass.rahmen)
            ForEach(Array(z.zeilen.enumerated()), id: \.offset) { _, zeile in
                protokollZeile(leuchte: LeuchtenFarbe(zeile.ampel),
                               titel: T(WLANBewertung.titelKey(zeile.thema)),
                               text: T(zeile.textKey),
                               herkunft: T(WLANBewertung.herkunft(zeile, befund: befund).textKey))
                Haarlinie()
            }
            protokollZeile(leuchte: .aus, titel: T("check.row.reading"), text: T("check.row.reading.text"),
                           herkunft: T(Herkunft.nichtPruefbar.textKey))
            Haarlinie()
            besucheZeile(befund)
        }
        .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius).stroke(HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
    }

    @ViewBuilder
    private func besucheZeile(_ befund: WLANBefund) -> some View {
        if !plus.freischaltung.erlaubt(.tagebuch) {
            protokollZeile(leuchte: .aus, titel: T("check.row.visits"), text: T("check.row.visits.plus"),
                           herkunft: T(Herkunft.tagebuch.textKey))
        } else if let name = befund.name {
            let b = daten.tagebuch.besuche(wlan: name)
            if b.gesamt == 0 {
                protokollZeile(leuchte: .aus, titel: T("check.row.visits.first"), text: T("check.row.visits.none"),
                               herkunft: T(Herkunft.tagebuch.textKey))
            } else {
                protokollZeile(leuchte: .aus, titel: T("check.row.visits.count", String(b.gesamt)),
                               text: T("check.row.visits.protected", String(b.geschuetzt)),
                               herkunft: T(Herkunft.tagebuch.textKey))
            }
        } else {
            protokollZeile(leuchte: .aus, titel: T("check.row.visits"), text: T("check.row.visits.noname"),
                           herkunft: T(Herkunft.tagebuch.textKey))
        }
    }

    private func protokollZeile(leuchte: LeuchtenFarbe, titel: String, text: String, herkunft: String) -> some View {
        HStack(alignment: .top, spacing: 4) {
            Leuchte(farbe: leuchte)
                .padding(.top, 4)
                .frame(width: 22, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(titel)
                    .font(HTStyle.Schrift.zeileStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                Text(text)
                    .font(HTStyle.Schrift.mini)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(herkunft)
                .font(HTStyle.Schrift.etikett)
                .foregroundStyle(HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 88, alignment: .leading)
                .padding(.top, 3)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    // MARK: Urteil

    private func urteil(_ befund: WLANBefund) -> some View {
        let z = WLANBewertung.zeugnis(befund)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Leuchte(farbe: LeuchtenFarbe(z.ampel))
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 1 }
                Text(T("check.verdict", T(z.ampel.textKey)))
                    .font(HTStyle.Schrift.regelStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T(z.empfehlungKey))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(HTStyle.Farbe.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: HTStyle.Mass.radius)
            .stroke(z.ampel == .rot ? HTStyle.Farbe.schlecht : HTStyle.Farbe.linie, lineWidth: HTStyle.Mass.rahmen))
        .accessibilityElement(children: .combine)
    }

    // MARK: Vertrautes WLAN

    @ViewBuilder
    private func vertrauenZeile(_ befund: WLANBefund) -> some View {
        if let name = befund.name {
            if befund.vertraut {
                Text(T("check.trusted.is", name))
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
            } else if plus.freischaltung.erlaubt(.autoSchutz) {
                VStack(alignment: .leading, spacing: 2) {
                    Button(T("check.trusted.add", name)) {
                        daten.vertrautHinzufuegen(name)
                        daten.letzterBefund?.vertraut = true
                    }
                    .font(HTStyle.Schrift.kleinStark)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
                    Text(T("check.trusted.own"))
                        .font(HTStyle.Schrift.mini)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Button(T("check.trusted.plus"), action: zeigeBezahlseite)
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.text)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: HTStyle.Mass.minZiel, alignment: .leading)
            }
        }
    }

    private func erklaerung(_ key: String) -> some View {
        Text(T(key))
            .font(HTStyle.Schrift.klein)
            .foregroundStyle(HTStyle.Farbe.text)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 2)
    }
}
