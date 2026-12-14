import XCTest
@testable import Schaltpult

final class TVLogicTests: XCTestCase {
    func testEveryKeyHasSamsungRokuSonyPhilipsCode() {
        for k in TVKey.allCases {
            XCTAssertNotNil(Keymap.samsung(k), "Samsung \(k)")
            XCTAssertNotNil(Keymap.roku(k), "Roku \(k)")
            XCTAssertNotNil(Keymap.sony(k), "Sony \(k)")
            XCTAssertNotNil(Keymap.philips(k), "Philips \(k)")
        }
        XCTAssertEqual(Keymap.samsung(.digit7), "KEY_7")
        XCTAssertEqual(Keymap.roku(.digit3), "Lit_3")
    }

    func testLGCoversEveryKeyViaButtonOrSSAP() {
        for k in TVKey.allCases {
            XCTAssertTrue(Keymap.lgButton(k) != nil || LGClient.ssapURI(k) != nil, "LG \(k)")
        }
    }

    func testSamsungURLAndMessages() {
        let u = SamsungClient.url(host: "192.168.178.40", token: "123")!.absoluteString
        XCTAssertTrue(u.hasPrefix("wss://192.168.178.40:8002/api/v2/channels/samsung.remote.control?name="))
        XCTAssertTrue(u.hasSuffix("&token=123"))
        XCTAssertTrue(SamsungClient.keyMessage("KEY_MUTE").contains("\"DataOfCmd\":\"KEY_MUTE\""))
        let msg = #"{"event":"ms.channel.connect","data":{"token":"98765","id":"x"}}"#
        XCTAssertEqual(SamsungClient.token(from: msg), "98765")
        XCTAssertNil(SamsungClient.token(from: #"{"event":"ms.channel.unauthorized"}"#))
    }

    func testLGRegisterMessageCarriesKey() throws {
        let s = LGClient.registerMessage(clientKey: "abc")
        let o = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(s.utf8)) as? [String: Any])
        XCTAssertEqual(o["type"] as? String, "register")
        XCTAssertEqual((o["payload"] as? [String: Any])?["client-key"] as? String, "abc")
    }

    func testRokuAppsParse() {
        let xml = #"<apps><app id="12" type="appl" version="5">Netflix</app><app id="837" type="appl">YouTube</app><app id="2285">Hulu &amp; Co</app></apps>"#
        let apps = RokuApps.parse(Data(xml.utf8))
        XCTAssertEqual(apps.map(\.id), ["12", "837", "2285"])
        XCTAssertEqual(apps.last?.name, "Hulu & Co")
    }

    func testNeighboursAndPrivate() {
        let n = LocalNet.neighbours(of: "192.168.178.23")
        XCTAssertEqual(n.count, 253)
        XCTAssertFalse(n.contains("192.168.178.23"))
        XCTAssertTrue(LocalNet.isPrivate("10.0.0.5"))
        XCTAssertTrue(LocalNet.isPrivate("172.20.1.1"))
        XCTAssertFalse(LocalNet.isPrivate("172.32.1.1"))
        XCTAssertFalse(LocalNet.isPrivate("8.8.8.8"))
        XCTAssertTrue(LocalNet.isValidIPv4("192.168.0.1"))
        XCTAssertFalse(LocalNet.isValidIPv4("192.168.0"))
        XCTAssertFalse(LocalNet.isValidIPv4("192.168.0.300"))
    }

    func testXMLTag() {
        XCTAssertEqual(XMLTag.value("model-name", in: "<a><model-name> Roku Express </model-name></a>"), "Roku Express")
        XCTAssertNil(XMLTag.value("x", in: "<x></x>"))
    }

    func testConnectionCheckStopsAtFirstProblem() {
        let other = ConnectionCheck.evaluate(onWifi: true, sameSubnet: false, reachable: false, allowed: nil, ms: nil)
        XCTAssertEqual(other.lines.count, 4)
        XCTAssertEqual(other.nextStepKey, "check.wifi.other")
        XCTAssertEqual(other.lines.last?.status, .pending)

        let denied = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, allowed: false, ms: 40)
        XCTAssertEqual(denied.nextStepKey, "check.allow.fail")

        let good = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, allowed: true, ms: 40)
        XCTAssertTrue(good.allGood)
        XCTAssertNil(good.nextStepKey)

        let slow = ConnectionCheck.evaluate(onWifi: true, sameSubnet: true, reachable: true, allowed: true, ms: 500)
        XCTAssertEqual(slow.nextStepKey, "check.speed.slow")
    }

    func testDemoClientRecords() async throws {
        let c = DemoClient(device: DemoClient.device)
        try await c.send(.volumeUp)
        try await c.type("Tatort")
        XCTAssertEqual(c.log, [.volumeUp])
        XCTAssertEqual(c.typed, "Tatort")
    }
}
