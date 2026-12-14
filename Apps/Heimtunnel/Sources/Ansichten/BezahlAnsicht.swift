import SwiftUI

/// Ehrliche Bezahlseite: Einmalkauf, kein Abo, Preis auf dem Knopf, Schließen sichtbar, Wiederherstellen.
struct BezahlAnsicht: View {
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.dismiss) private var schliessen

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: HTStyle.Mass.abstand) {
                    Text(T("pay.title"))
                        .font(HTStyle.Schrift.zustand)
                        .padding(.top, HTStyle.Mass.abstand)
                    Text(T("pay.subtitle"))
                        .font(HTStyle.Schrift.zeile)
                        .foregroundStyle(HTStyle.Farbe.leise)
                        .fixedSize(horizontal: false, vertical: true)

                    Abschnitt(titel: T("pay.plus.title")) {
                        punkt("pay.plus.auto")
                        punkt("pay.plus.homes")
                        punkt("pay.plus.diary")
                    }
                    Abschnitt(titel: T("pay.free.title")) {
                        punkt("pay.free.1")
                        punkt("pay.free.2")
                    }

                    if plus.hatPlus {
                        Text(T("profile.plus.active"))
                            .font(HTStyle.Schrift.zeileStark)
                            .foregroundStyle(HTStyle.Farbe.gut)
                    } else {
                        Button {
                            Task { await plus.kaufen() }
                        } label: {
                            if plus.kaufLaeuft {
                                ProgressView().tint(HTStyle.Farbe.aufAkzent)
                            } else if let p = plus.produkt {
                                Text(T("pay.buy", p.displayPrice))
                            } else {
                                Text(T("pay.loading"))
                            }
                        }
                        .buttonStyle(HTHauptKnopf(aktiv: plus.produkt != nil))
                        .disabled(plus.produkt == nil || plus.kaufLaeuft)
                        Text(T("pay.once"))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.leise)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let key = plus.hinweisKey {
                        Text(T(key))
                            .font(HTStyle.Schrift.klein)
                            .foregroundStyle(HTStyle.Farbe.text)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Button(T("pay.restore")) { Task { await plus.wiederherstellen() } }
                        .buttonStyle(HTNebenKnopf())
                }
                .padding(.horizontal, HTStyle.Mass.rand)
                .padding(.bottom, HTStyle.Mass.abstand * 2)
            }
            .background(HTStyle.Farbe.grund)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { schliessen() }
                }
            }
            .task { if plus.produkt == nil { await plus.laden() } }
        }
    }

    private func punkt(_ key: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: HTStyle.Mass.eng) {
            Rectangle().fill(HTStyle.Farbe.akzent).frame(width: 8, height: 2).accessibilityHidden(true)
            Text(T(key))
                .font(HTStyle.Schrift.zeile)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}
