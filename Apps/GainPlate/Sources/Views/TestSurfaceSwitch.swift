import SwiftUI

/// Nur in der Test-Fassung (TestFlight oder Entwicklung): Schalter zwischen Fassung 1 und der nahen Fassung, damit der
/// Inhaber beide in einer TestFlight-Fassung vergleichen kann (Planänderung 4.12.2026, Stufe 1). In der
/// App-Store-Fassung nie sichtbar (`DepthTestLog.isAvailable`, Sandbox-Beleg).
struct TestSurfaceSwitch: View {
    @AppStorage(NewSurface.defaultsKey) private var on = NewSurface.testDefault
    @AppStorage(SurfaceStyle.stage2DefaultsKey) private var stage2 = SurfaceStyle.stage2Default

    var body: some View {
        if DepthTestLog.isAvailable && !NewSurface.released {
            Toggle(isOn: $on) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("ns.test.switch"))
                    Text(T("ns.test.switch.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                }
            }
            if on {
                Toggle(isOn: $stage2) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("ns.test.stage2"))
                        Text(T("ns.test.stage2.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    }
                }
            }
        }
    }
}
