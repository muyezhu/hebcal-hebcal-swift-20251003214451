import XCTest
@testable import Hebcal

final class ShabbatTests: XCTestCase {
    let newYorkLatitude = 40.7128
    let newYorkLongitude = -74.0060
    let jerusalemLatitude = 31.778
    let jerusalemLongitude = 35.235

    func testCandleLighting() {
        let date = Date()
        let timeZone = TimeZone(identifier: "America/New_York")!
        
        let candleLightingTime = Shabbat.candleLighting(date: date, latitude: newYorkLatitude, longitude: newYorkLongitude, timeZone: timeZone)
        XCTAssertNotNil(candleLightingTime)
    }

    func testCandleLightingJerusalem() {
        let date = Date()
        let timeZone = TimeZone(identifier: "Asia/Jerusalem")!

        let candleLightingTime = Shabbat.candleLighting(date: date, latitude: jerusalemLatitude, longitude: jerusalemLongitude, timeZone: timeZone)
        XCTAssertNotNil(candleLightingTime)
    }

    func testHavdalahMinutes() {
        let date = Date()
        let timeZone = TimeZone(identifier: "America/New_York")!

        let havdalahTime = Shabbat.havdalah(date: date, latitude: newYorkLatitude, longitude: newYorkLongitude, timeZone: timeZone, method: .minutesAfterSunset(42))
        XCTAssertNotNil(havdalahTime)
    }

    func testHavdalahAngle() {
        let date = Date()
        let timeZone = TimeZone(identifier: "America/New_York")!

        let havdalahTime = Shabbat.havdalah(date: date, latitude: newYorkLatitude, longitude: newYorkLongitude, timeZone: timeZone, method: .solarAngle(8.75))
        XCTAssertNotNil(havdalahTime)
    }

    static var allTests = [
        ("testCandleLighting", testCandleLighting),
        ("testCandleLightingJerusalem", testCandleLightingJerusalem),
        ("testHavdalahMinutes", testHavdalahMinutes),
        ("testHavdalahAngle", testHavdalahAngle),
    ]
}