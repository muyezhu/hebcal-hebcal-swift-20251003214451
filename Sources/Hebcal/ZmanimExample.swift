//
//  ZmanimExample.swift
//  Hebcal
//
//  Example usage of the Zmanim (Shabbat times) calculations
//

import Foundation

/// Example usage of Zmanim calculations
public struct ZmanimExample {
    
    /// Example: Get Shabbat times for a specific location
    public static func exampleShabbatTimes() {
        // Example locations
        let locations = [
            (name: "New York", lat: 40.7128, lon: -74.0060, tz: TimeZone(identifier: "America/New_York")!),
            (name: "Jerusalem", lat: 31.7683, lon: 35.2137, tz: TimeZone(identifier: "Asia/Jerusalem")!),
            (name: "London", lat: 51.5074, lon: -0.1278, tz: TimeZone(identifier: "Europe/London")!),
            (name: "Los Angeles", lat: 34.0522, lon: -118.2437, tz: TimeZone(identifier: "America/Los_Angeles")!)
        ]
        
        // Get next Friday
        let calendar = Calendar(identifier: .gregorian)
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
        components.weekday = 6 // Friday
        guard let friday = calendar.date(from: components) else { return }
        
        print("Shabbat Times for \(friday)")
        print("=" .padding(toLength: 50, withPad: "=", startingAt: 0))
        
        for location in locations {
            let isJerusalem = Zmanim.isJerusalem(latitude: location.lat, longitude: location.lon)
            
            // Get candle lighting and Havdalah times
            let (candleLighting, havdalah) = Zmanim.shabbatTimes(
                fridayDate: friday,
                latitude: location.lat,
                longitude: location.lon,
                timeZone: location.tz,
                isJerusalem: isJerusalem,
                havdalahOption: .threeSmallStars
            )
            
            print("\n\(location.name):")
            if let candles = candleLighting {
                let formatted = Zmanim.formatTime(candles, timeZone: location.tz)
                print("  Candle Lighting: \(formatted)")
                if isJerusalem {
                    print("    (40 minutes before sunset - Jerusalem custom)")
                } else {
                    print("    (18 minutes before sunset)")
                }
            }
            
            if let havdalah = havdalah {
                let formatted = Zmanim.formatTime(havdalah, timeZone: location.tz)
                print("  Havdalah: \(formatted)")
                print("    (Three small stars visible)")
            }
        }
    }
    
    /// Example: Different Havdalah options
    public static func exampleHavdalahOptions() {
        // Use New York as example
        let nyLat = 40.7128
        let nyLon = -74.0060
        let nyTZ = TimeZone(identifier: "America/New_York")!
        
        // Get next Saturday
        let calendar = Calendar(identifier: .gregorian)
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
        components.weekday = 7 // Saturday
        guard let saturday = calendar.date(from: components) else { return }
        
        print("\nHavdalah Options for New York")
        print("=" .padding(toLength: 50, withPad: "=", startingAt: 0))
        print("Date: \(saturday)\n")
        
        let options: [(HavdalahOption, String)] = [
            (.threeMediumStars, "Three Medium Stars (Conservative)"),
            (.threeSmallStars, "Three Small Stars (Orthodox)"),
            (.fiftyMinutes, "50 Minutes (Rabbi Moshe Feinstein)"),
            (.seventyTwoMinutes, "72 Minutes (Rabbeinu Tam)"),
            (.customMinutes(60), "Custom: 60 Minutes"),
            (.customDegrees(6.0), "Custom: 6° Below Horizon")
        ]
        
        for (option, description) in options {
            if let havdalah = Zmanim.havdalahTime(
                for: saturday,
                latitude: nyLat,
                longitude: nyLon,
                timeZone: nyTZ,
                option: option
            ) {
                let formatted = Zmanim.formatTime(havdalah, timeZone: nyTZ)
                print("\(description): \(formatted)")
            }
        }
    }
    
    /// Example: Using Date extensions
    public static func exampleDateExtensions() {
        // Get specific Friday date
        var components = DateComponents()
        components.year = 2024
        components.month = 12
        components.day = 20 // December 20, 2024 is a Friday
        components.hour = 12
        
        let calendar = Calendar(identifier: .gregorian)
        guard let friday = calendar.date(from: components) else { return }
        
        let miami = (lat: 25.7617, lon: -80.1918, tz: TimeZone(identifier: "America/New_York")!)
        
        print("\nUsing Date Extensions")
        print("=" .padding(toLength: 50, withPad: "=", startingAt: 0))
        print("Miami, FL - December 20, 2024\n")
        
        // Use the convenient Date extension
        if let candleLighting = friday.candleLightingTime(
            latitude: miami.lat,
            longitude: miami.lon,
            timeZone: miami.tz
        ) {
            print("Candle Lighting: \(Zmanim.formatTime(candleLighting, timeZone: miami.tz))")
        }
        
        // Get Saturday for Havdalah
        if let saturday = calendar.date(byAdding: .day, value: 1, to: friday),
           let havdalah = saturday.havdalahTime(
            latitude: miami.lat,
            longitude: miami.lon,
            timeZone: miami.tz,
            option: .fiftyMinutes
           ) {
            print("Havdalah (50 min): \(Zmanim.formatTime(havdalah, timeZone: miami.tz))")
        }
    }
    
    /// Run all examples
    public static func runAllExamples() {
        exampleShabbatTimes()
        print("\n")
        exampleHavdalahOptions()
        print("\n")
        exampleDateExtensions()
    }
}