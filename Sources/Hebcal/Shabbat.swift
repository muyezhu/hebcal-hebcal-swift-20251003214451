import Foundation
import SunCalc

public struct Shabbat {
    private static let JERUSALEM_LATITUDE = 31.778
    private static let JERUSALEM_LONGITUDE = 35.235

    public enum HavdalahMethod {
        case minutesAfterSunset(Int)
        case solarAngle(Double)
    }

    private static func dateForCalculation(date: Date, timeZone: TimeZone) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        var noonComponents = DateComponents()
        noonComponents.year = components.year
        noonComponents.month = components.month
        noonComponents.day = components.day
        noonComponents.hour = 12
        noonComponents.timeZone = timeZone
        return calendar.date(from: noonComponents) ?? date
    }

    public static func candleLighting(date: Date, latitude: Double, longitude: Double, timeZone: TimeZone) -> Date? {
        let calculationDate = dateForCalculation(date: date, timeZone: timeZone)
        guard let sunset = SunCalc.getTimes(date: calculationDate, latitude: latitude, longitude: longitude).sunset else {
            return nil
        }

        let isJerusalem = abs(latitude - JERUSALEM_LATITUDE) < 0.1 && abs(longitude - JERUSALEM_LONGITUDE) < 0.1
        let minutesBeforeSunset = isJerusalem ? 40 : 18

        return Calendar.current.date(byAdding: .minute, value: -minutesBeforeSunset, to: sunset)
    }

    public static func havdalah(date: Date, latitude: Double, longitude: Double, timeZone: TimeZone, method: HavdalahMethod) -> Date? {
        let calculationDate = dateForCalculation(date: date, timeZone: timeZone)
        
        switch method {
        case .minutesAfterSunset(let minutes):
            guard let sunset = SunCalc.getTimes(date: calculationDate, latitude: latitude, longitude: longitude).sunset else {
                return nil
            }
            return Calendar.current.date(byAdding: .minute, value: minutes, to: sunset)
        case .solarAngle(let angle):
            let angleName = "havdalahAngle"
            SunCalc.addTime(angle: angle, morningName: "morning\(angleName)", eveningName: "evening\(angleName)")
            let sunTimes = SunCalc.getTimes(date: calculationDate, latitude: latitude, longitude: longitude)
            return sunTimes.customTimes["evening\(angleName)"]
        }
    }
}