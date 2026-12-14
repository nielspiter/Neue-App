import SwiftUI

/// Tagebuch (Plus): wann und wo geschützt. Nur auf dem Gerät, höchstens 500 Einträge.
struct TagebuchAnsicht: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var plus: PlusStore
    let zeigeBezahlseite: () -> Void
    @State private var leerenFragen = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
                    Text(T("diary.title"))
                        .font(HTStyle.Schrift.titel)
                        .padding(.top, HTStyle.Mass.abstand)
                    if plus.freischaltung.erlaubt(.tagebuch) {
                        inhalt
                    } else {
                        PlusHinweis(text: T("diary.plus"), oeffnen: zeigeBezahlseite)
                    }
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar(.hidden, for: .navigationBar)
            .confirmationDialog(T("diary.clear.title"), isPresented: $leerenFragen, titleVisibility: .visible) {
                Button(T("diary.clear.confirm"), role: .destructive) { daten.tagebuchLeeren() }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
    }

    @ViewBuilder
    private var inhalt: some View {
        let tb = daten.tagebuch
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.abstand) {
            kennzahl(tb.geschuetzteDauer.dauerText, T("diary.sum.time"))
            kennzahl(String(tb.geschuetzteWLANs), T("diary.sum.networks"))
        }
        Text(T("diary.local"))
            .font(HTStyle.Schrift.klein)
            .foregroundStyle(HTStyle.Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
        Abschnitt(titel: T("diary.entries")) {
            if tb.eintraege.isEmpty {
                Text(T("diary.empty")).font(HTStyle.Schrift.zeile).foregroundStyle(HTStyle.Farbe.leise)
            }
            ForEach(tb.eintraege) { e in
                eintragZeile(e)
                Rectangle().fill(HTStyle.Farbe.linie).frame(height: HTStyle.Mass.linie)
            }
        }
        if !tb.eintraege.isEmpty {
            Button(T("diary.clear")) { leerenFragen = true }
                .font(HTStyle.Schrift.klein.weight(.semibold))
                .foregroundStyle(HTStyle.Farbe.schlecht)
                .frame(minHeight: HTStyle.Mass.minZiel)
        }
    }

    private func kennzahl(_ wert: String, _ titel: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(wert).font(HTStyle.Schrift.zahl).foregroundStyle(HTStyle.Farbe.text)
            Text(titel).font(HTStyle.Schrift.klein).foregroundStyle(HTStyle.Farbe.leise)
        }
        .accessibilityElement(children: .combine)
    }

    private func eintragZeile(_ e: TagebuchEintrag) -> some View {
        HStack(alignment: .top, spacing: HTStyle.Mass.eng + 4) {
            Rectangle()
                .fill(e.geschuetzt ? HTStyle.Farbe.gut : HTStyle.Farbe.warnung)
                .frame(width: HTStyle.Mass.ampelBalken)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(e.wlanName ?? T("diary.cellular"))
                    .font(HTStyle.Schrift.zeileStark)
                Text(e.beginn.tagUndZeit)
                    .font(HTStyle.Schrift.klein)
                    .foregroundStyle(HTStyle.Farbe.leise)
            }
            Spacer()
            Text(e.geschuetzt ? T("diary.protected", e.dauer.dauerText) : T("diary.unprotected"))
                .font(HTStyle.Schrift.klein)
                .foregroundStyle(e.geschuetzt ? HTStyle.Farbe.text : HTStyle.Farbe.warnung)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 6)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
