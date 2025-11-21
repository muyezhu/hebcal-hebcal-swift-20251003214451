import Foundation
import SunCalc

/// The available opinions for determining the end of Shabbat.
public enum HavdalahOpinion: String, CaseIterable, Hashable {
    /// Appearance of three medium stars – sun 7°5′ below the horizon (≈42 minutes after sunset).
    case threeMediumStars
    /// Appearance of three small stars – sun 8.5° below the horizon.
    case threeSmallStars
    /// A fixed 50 minutes after sunset.
    case fiftyMinutes
    /// 72 minutes after sunset (Rabbeinu Tam).
    case rabbeinuTam

    var targetSunAltitude: Double? {
        switch self {
        case .threeMediumStars:
            // 7 degrees 5 arcminutes below the horizon.
            return -7.0 - (5.0 / 60.0)
        case .threeSmallStars:
            return -8.5
        case .fiftyMinutes, .rabbeinuTam:
            return nil
        }
    }

    var fixedMinutesAfterSunset: Double? {
        switch self {
        case .threeMediumStars, .threeSmallStars:
            return nil
        case .fiftyMinutes:
            return 50
        case .rabbeinuTam:
            return 72
        }
    }
}

/// A container describing the Shabbat-related solar times for a given location and week.
public struct ShabbatTimes {
    /// The geographic latitude used for the calculation.
    public let latitude: Double
    /// The geographic longitude used for the calculation.
    public let longitude: Double
    /// The timezone used for the calculation.
    public let timeZone: TimeZone
    /// The civil date of Shabbat (Saturday) in the provided timezone.
    public let shabbatDate: Date
    /// The local sunset on Friday evening.
    public let fridaySunset: Date
    /// The candle lighting time on Friday evening.
    public let candleLighting: Date
    /// The local sunset on Saturday evening.
    public let saturdaySunset: Date
    /// Havdalah times keyed by the opinion that produced them.
    public let havdalahTimes: [HavdalahOpinion: Date]
    /// Indicates whether the Jerusalem candle lighting custom (40 minutes before sunset) was applied.
    public let usedJerusalemCandleLighting: Bool
}

/// Errors thrown by `ShabbatTimesCalculator`.
public enum ShabbatTimesCalculatorError: Error, LocalizedError, Equatable {
    case invalidTimeZoneIdentifier(String)
    case solarEventUnavailable

    public var errorDescription: String? {
        switch self {
        case .invalidTimeZoneIdentifier(let identifier):
            return "Invalid timezone identifier: \(identifier)"
        case .solarEventUnavailable:
            return "Unable to determine the requested solar event for the supplied location/date."
        }
    }
}

/// Provides Shabbat candle lighting and Havdalah times.
public enum ShabbatTimesCalculator {
    private static let jerusalemLatitude = 31.778
    private static let jerusalemLongitude = 35.235
    private static let earthRadiusKilometers = 6371.0
    private static let jerusalemRadiusKilometers = 30.0

    /// Calculates the Shabbat-related solar times for the week containing the provided Shabbat date.
    /// - Parameters:
    ///   - shabbatDate: A `Date` that falls on the civil Saturday of the desired Shabbat (in the provided timezone).
    ///   - latitude: Latitude in decimal degrees.
    ///   - longitude: Longitude in decimal degrees.
    ///   - timeZoneIdentifier: An IANA timezone identifier.
    ///   - opinions: Which Havdalah opinions to compute. Defaults to all supported opinions.
    /// - Returns: A `ShabbatTimes` structure describing the requested solar times.
    public static func calculate(
        for shabbatDate: Date,
        latitude: Double,
        longitude: Double,
        timeZoneIdentifier: String,
        opinions: [HavdalahOpinion] = HavdalahOpinion.allCases
    ) throws -> ShabbatTimes {
        guard let timeZone = TimeZone(identifier: timeZoneIdentifier) else {
            throw ShabbatTimesCalculatorError.invalidTimeZoneIdentifier(timeZoneIdentifier)
        }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let saturday = calendar.startOfDay(for: shabbatDate)
        guard
            let friday = calendar.date(byAdding: .day, value: -1, to: saturday),
            let fridayNoon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: friday),
            let saturdayNoon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: saturday)
        else {
            throw ShabbatTimesCalculatorError.solarEventUnavailable
        }

        guard
            let fridaySunset = SunCalc.getTimes(date: fridayNoon, latitude: latitude, longitude: longitude).sunset,
            let saturdaySunset = SunCalc.getTimes(date: saturdayNoon, latitude: latitude, longitude: longitude).sunset
        else {
            throw ShabbatTimesCalculatorError.solarEventUnavailable
        }

        let usedJerusalemCustom = isJerusalem(latitude: latitude, longitude: longitude)
        let candleLightingOffsetMinutes = usedJerusalemCustom ? 40.0 : 18.0
        let candleLighting = fridaySunset.addingTimeInterval(-candleLightingOffsetMinutes * 60)

        var havdalahTimes = [HavdalahOpinion: Date]()
        for opinion in opinions {
            if let minutes = opinion.fixedMinutesAfterSunset {
                let havdalah = saturdaySunset.addingTimeInterval(minutes * 60)
                havdalahTimes[opinion] = havdalah
                continue
            }

            if let altitude = opinion.targetSunAltitude,
               let havdalah = sunAltitudeTime(
                    after: saturdaySunset,
                    targetAltitude: altitude,
                    latitude: latitude,
                    longitude: longitude
               ) {
                havdalahTimes[opinion] = havdalah
            }
        }

        return ShabbatTimes(
            latitude: latitude,
            longitude: longitude,
            timeZone: timeZone,
            shabbatDate: saturday,
            fridaySunset: fridaySunset,
            candleLighting: candleLighting,
            saturdaySunset: saturdaySunset,
            havdalahTimes: havdalahTimes,
            usedJerusalemCandleLighting: usedJerusalemCustom
        )
    }

    private static func isJerusalem(latitude: Double, longitude: Double) -> Bool {
        let distance = haversineDistance(
            latitude1: latitude,
            longitude1: longitude,
            latitude2: jerusalemLatitude,
            longitude2: jerusalemLongitude
        )
        return distance <= jerusalemRadiusKilometers
    }

    private static func haversineDistance(
        latitude1: Double,
        longitude1: Double,
        latitude2: Double,
        longitude2: Double
    ) -> Double {
        let lat1 = latitude1 * Double.pi / 180
        let lat2 = latitude2 * Double.pi / 180
        let deltaLat = (latitude2 - latitude1) * Double.pi / 180
        let deltaLon = (longitude2 - longitude1) * Double.pi / 180

        let a = sin(deltaLat / 2) * sin(deltaLat / 2)
            + cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2)
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        return earthRadiusKilometers * c
    }

    private static func sunAltitudeTime(
        after start: Date,
        targetAltitude: Double,
        latitude: Double,
        longitude: Double
    ) -> Date? {
        let targetRadians = targetAltitude * Double.pi / 180

        var lower = start
        var upper = start.addingTimeInterval(3 * 3600)
        let lowerAltitude = SunCalc.getSunPosition(
            timeAndDate: lower,
            latitude: latitude,
            longitude: longitude
        ).altitude

        var upperAltitude = SunCalc.getSunPosition(
            timeAndDate: upper,
            latitude: latitude,
            longitude: longitude
        ).altitude

        if lowerAltitude <= targetRadians {
            return lower
        }

        if upperAltitude > targetRadians {
            upper = start.addingTimeInterval(6 * 3600)
            upperAltitude = SunCalc.getSunPosition(
                timeAndDate: upper,
                latitude: latitude,
                longitude: longitude
            ).altitude
            if upperAltitude > targetRadians {
                return nil
            }
        }

        var result = upper
        for _ in 0..<50 {
            let midpoint = Date(timeIntervalSince1970: (lower.timeIntervalSince1970 + upper.timeIntervalSince1970) / 2)
            let midpointAltitude = SunCalc.getSunPosition(
                timeAndDate: midpoint,
                latitude: latitude,
                longitude: longitude
            ).altitude
            if midpointAltitude <= targetRadians {
                result = midpoint
                upper = midpoint
            } else {
                lower = midpoint
            }
        }

        return result
    }
}