//
//  Zmanim.swift
//  Hebcal
//
//  Calculations for Shabbat candle lighting and Havdalah times
//

import Foundation
import SunCalc

/// Options for calculating Havdalah (end of Shabbat) time
public enum HavdalahOption {
    /// Three medium-sized stars visible (sun 7°5′ below horizon, ~42 minutes after sunset)
    /// Common in Conservative Judaism
    case threeMediumStars
    
    /// Three small stars visible (sun 8.5° below horizon)
    /// Common in Orthodox Judaism
    case threeSmallStars
    
    /// Fixed 50 minutes after sunset
    /// Ruling by Rabbi Moshe Feinstein for simplicity in the United States
    case fiftyMinutes
    
    /// 72 minutes after sunset (opinion of Rabbeinu Tam)
    /// Common in Chasidic and Charedi communities
    case seventyTwoMinutes
    
    /// Custom number of minutes after sunset
    case customMinutes(Int)
    
    /// Custom degrees below horizon
    case customDegrees(Double)
}

/// Zmanim (halachic times) calculator for Shabbat and holiday times
public class Zmanim {
    
    /// Calculate candle lighting time for Shabbat or holidays
    /// - Parameters:
    ///   - date: The date to calculate for (should be a Friday for Shabbat)
    ///   - latitude: Latitude of the location
    ///   - longitude: Longitude of the location
    ///   - timeZone: TimeZone for the location
    ///   - isJerusalem: Whether the location is Jerusalem (uses 40 minutes before sunset instead of 18)
    /// - Returns: The candle lighting time, or nil if sunset cannot be calculated
    public static func candleLightingTime(
        for date: Date,
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone,
        isJerusalem: Bool = false
    ) -> Date? {
        // Get sunset time using SunCalc
        let sunTimes = SunCalc.getTimes(date: date, latitude: latitude, longitude: longitude)
        
        guard let sunset = sunTimes["sunset"] else {
            return nil
        }
        
        // Jerusalem uses 40 minutes before sunset, elsewhere uses 18 minutes
        let minutesBeforeSunset = isJerusalem ? 40.0 : 18.0
        
        // Calculate candle lighting time
        return sunset.addingTimeInterval(-minutesBeforeSunset * 60)
    }
    
    /// Calculate Havdalah (end of Shabbat) time
    /// - Parameters:
    ///   - date: The date to calculate for (should be a Saturday for Shabbat)
    ///   - latitude: Latitude of the location
    ///   - longitude: Longitude of the location
    ///   - timeZone: TimeZone for the location
    ///   - option: The method to use for calculating Havdalah time
    /// - Returns: The Havdalah time, or nil if it cannot be calculated
    public static func havdalahTime(
        for date: Date,
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone,
        option: HavdalahOption = .threeSmallStars
    ) -> Date? {
        // Get sunset time using SunCalc
        let sunTimes = SunCalc.getTimes(date: date, latitude: latitude, longitude: longitude)
        
        guard let sunset = sunTimes["sunset"] else {
            return nil
        }
        
        switch option {
        case .threeMediumStars:
            // Sun 7°5′ below horizon (approximately 42 minutes after sunset)
            return timeWhenSunAt(degrees: -7.0833, after: sunset, date: date, 
                                latitude: latitude, longitude: longitude) 
                   ?? sunset.addingTimeInterval(42 * 60)
            
        case .threeSmallStars:
            // Sun 8.5° below horizon
            return timeWhenSunAt(degrees: -8.5, after: sunset, date: date,
                                latitude: latitude, longitude: longitude)
                   ?? sunset.addingTimeInterval(50 * 60)
            
        case .fiftyMinutes:
            // Fixed 50 minutes after sunset
            return sunset.addingTimeInterval(50 * 60)
            
        case .seventyTwoMinutes:
            // Fixed 72 minutes after sunset (Rabbeinu Tam)
            return sunset.addingTimeInterval(72 * 60)
            
        case .customMinutes(let minutes):
            // Custom number of minutes after sunset
            return sunset.addingTimeInterval(Double(minutes) * 60)
            
        case .customDegrees(let degrees):
            // Custom degrees below horizon
            return timeWhenSunAt(degrees: -abs(degrees), after: sunset, date: date,
                                latitude: latitude, longitude: longitude)
        }
    }
    
    /// Calculate the time when the sun reaches a specific angle below the horizon
    /// - Parameters:
    ///   - degrees: Degrees below horizon (negative value)
    ///   - after: Reference time (usually sunset)
    ///   - date: The date to calculate for
    ///   - latitude: Latitude of the location
    ///   - longitude: Longitude of the location
    /// - Returns: The time when sun reaches the specified angle, or nil if not calculable
    private static func timeWhenSunAt(
        degrees: Double,
        after referenceTime: Date,
        date: Date,
        latitude: Double,
        longitude: Double
    ) -> Date? {
        // Start checking from sunset time
        var checkTime = referenceTime
        let maxIterations = 180 // Check up to 3 hours after sunset
        
        for _ in 0..<maxIterations {
            let position = SunCalc.getPosition(date: checkTime, latitude: latitude, longitude: longitude)
            let altitude = position["altitude"] ?? 0
            let altitudeDegrees = altitude * 180 / .pi
            
            if altitudeDegrees <= degrees {
                return checkTime
            }
            
            // Check every minute
            checkTime = checkTime.addingTimeInterval(60)
        }
        
        // If we can't find the exact time, estimate based on typical values
        // Approximate time for sun to move 1 degree varies by latitude and season
        // Using a rough average of 4 minutes per degree
        let degreesBelow = abs(degrees)
        let estimatedMinutes = degreesBelow * 4
        return referenceTime.addingTimeInterval(estimatedMinutes * 60)
    }
    
    /// Get both candle lighting and Havdalah times for a Shabbat
    /// - Parameters:
    ///   - fridayDate: The Friday date for Shabbat
    ///   - latitude: Latitude of the location
    ///   - longitude: Longitude of the location
    ///   - timeZone: TimeZone for the location
    ///   - isJerusalem: Whether the location is Jerusalem
    ///   - havdalahOption: The method to use for calculating Havdalah time
    /// - Returns: A tuple of (candleLighting, havdalah) times, or nil values if not calculable
    public static func shabbatTimes(
        fridayDate: Date,
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone,
        isJerusalem: Bool = false,
        havdalahOption: HavdalahOption = .threeSmallStars
    ) -> (candleLighting: Date?, havdalah: Date?) {
        
        // Get candle lighting time for Friday
        let candleLighting = candleLightingTime(
            for: fridayDate,
            latitude: latitude,
            longitude: longitude,
            timeZone: timeZone,
            isJerusalem: isJerusalem
        )
        
        // Calculate Saturday date (next day)
        let calendar = Calendar(identifier: .gregorian)
        guard let saturdayDate = calendar.date(byAdding: .day, value: 1, to: fridayDate) else {
            return (candleLighting, nil)
        }
        
        // Get Havdalah time for Saturday
        let havdalah = havdalahTime(
            for: saturdayDate,
            latitude: latitude,
            longitude: longitude,
            timeZone: timeZone,
            option: havdalahOption
        )
        
        return (candleLighting, havdalah)
    }
    
    /// Check if a given location is considered Jerusalem for halachic purposes
    /// - Parameters:
    ///   - latitude: Latitude of the location
    ///   - longitude: Longitude of the location
    /// - Returns: true if the location is within Jerusalem's halachic boundaries
    public static func isJerusalem(latitude: Double, longitude: Double) -> Bool {
        // Jerusalem's approximate coordinates
        let jerusalemLat = 31.7683
        let jerusalemLon = 35.2137
        
        // Consider locations within approximately 0.1 degrees (~11 km) as Jerusalem
        let latDiff = abs(latitude - jerusalemLat)
        let lonDiff = abs(longitude - jerusalemLon)
        
        return latDiff < 0.1 && lonDiff < 0.1
    }
    
    /// Format a time for display
    /// - Parameters:
    ///   - date: The date/time to format
    ///   - timeZone: The timezone to use for formatting
    ///   - locale: The locale to use for formatting (defaults to current)
    /// - Returns: A formatted time string
    public static func formatTime(
        _ date: Date,
        timeZone: TimeZone,
        locale: Locale = Locale.current
    ) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        formatter.timeZone = timeZone
        formatter.locale = locale
        return formatter.string(from: date)
    }
}

/// Extension to make Zmanim calculations more convenient on Date
public extension Date {
    
    /// Get Shabbat candle lighting time for this date (should be a Friday)
    /// - Parameters:
    ///   - latitude: Latitude of the location
    ///   - longitude: Longitude of the location
    ///   - timeZone: TimeZone for the location
    ///   - isJerusalem: Whether the location is Jerusalem
    /// - Returns: The candle lighting time, or nil if not calculable
    func candleLightingTime(
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone,
        isJerusalem: Bool? = nil
    ) -> Date? {
        let useJerusalemTime = isJerusalem ?? Zmanim.isJerusalem(latitude: latitude, longitude: longitude)
        return Zmanim.candleLightingTime(
            for: self,
            latitude: latitude,
            longitude: longitude,
            timeZone: timeZone,
            isJerusalem: useJerusalemTime
        )
    }
    
    /// Get Havdalah time for this date (should be a Saturday)
    /// - Parameters:
    ///   - latitude: Latitude of the location
    ///   - longitude: Longitude of the location
    ///   - timeZone: TimeZone for the location
    ///   - option: The method to use for calculating Havdalah time
    /// - Returns: The Havdalah time, or nil if not calculable
    func havdalahTime(
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone,
        option: HavdalahOption = .threeSmallStars
    ) -> Date? {
        return Zmanim.havdalahTime(
            for: self,
            latitude: latitude,
            longitude: longitude,
            timeZone: timeZone,
            option: option
        )
    }
}