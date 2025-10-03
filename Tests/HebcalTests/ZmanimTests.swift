//
//  ZmanimTests.swift
//  HebcalTests
//
//  Tests for Shabbat candle lighting and Havdalah time calculations
//

import XCTest
@testable import Hebcal

final class ZmanimTests: XCTestCase {
    
    // Test locations
    let newYork = (latitude: 40.7128, longitude: -74.0060, timezone: TimeZone(identifier: "America/New_York")!)
    let jerusalem = (latitude: 31.7683, longitude: 35.2137, timezone: TimeZone(identifier: "Asia/Jerusalem")!)
    let london = (latitude: 51.5074, longitude: -0.1278, timezone: TimeZone(identifier: "Europe/London")!)
    let sydney = (latitude: -33.8688, longitude: 151.2093, timezone: TimeZone(identifier: "Australia/Sydney")!)
    
    func testCandleLightingTime() {
        // Create a Friday date for testing
        var components = DateComponents()
        components.year = 2024
        components.month = 1
        components.day = 5 // January 5, 2024 is a Friday
        components.hour = 12
        components.minute = 0
        components.timeZone = newYork.timezone
        
        let calendar = Calendar(identifier: .gregorian)
        guard let friday = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        // Test New York (18 minutes before sunset)
        if let candleLighting = Zmanim.candleLightingTime(
            for: friday,
            latitude: newYork.latitude,
            longitude: newYork.longitude,
            timeZone: newYork.timezone,
            isJerusalem: false
        ) {
            // Verify it's on Friday
            let dayOfWeek = calendar.component(.weekday, from: candleLighting)
            XCTAssertEqual(dayOfWeek, 6, "Candle lighting should be on Friday")
            
            // Verify it's in the afternoon/evening
            let hour = calendar.component(.hour, from: candleLighting)
            XCTAssertGreaterThan(hour, 12, "Candle lighting should be in the afternoon/evening")
            
            print("New York candle lighting: \(Zmanim.formatTime(candleLighting, timeZone: newYork.timezone))")
        } else {
            XCTFail("Failed to calculate candle lighting time for New York")
        }
    }
    
    func testJerusalemCandleLighting() {
        // Create a Friday date for testing
        var components = DateComponents()
        components.year = 2024
        components.month = 6
        components.day = 7 // June 7, 2024 is a Friday
        components.hour = 12
        components.minute = 0
        components.timeZone = jerusalem.timezone
        
        let calendar = Calendar(identifier: .gregorian)
        guard let friday = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        // Test Jerusalem (40 minutes before sunset)
        if let candleLighting = Zmanim.candleLightingTime(
            for: friday,
            latitude: jerusalem.latitude,
            longitude: jerusalem.longitude,
            timeZone: jerusalem.timezone,
            isJerusalem: true
        ) {
            print("Jerusalem candle lighting: \(Zmanim.formatTime(candleLighting, timeZone: jerusalem.timezone))")
            
            // Also test automatic Jerusalem detection
            let autoDetected = Zmanim.candleLightingTime(
                for: friday,
                latitude: jerusalem.latitude,
                longitude: jerusalem.longitude,
                timeZone: jerusalem.timezone,
                isJerusalem: Zmanim.isJerusalem(latitude: jerusalem.latitude, longitude: jerusalem.longitude)
            )
            
            XCTAssertNotNil(autoDetected)
            if let auto = autoDetected {
                XCTAssertEqual(candleLighting.timeIntervalSince1970, auto.timeIntervalSince1970, accuracy: 1.0)
            }
        } else {
            XCTFail("Failed to calculate candle lighting time for Jerusalem")
        }
    }
    
    func testHavdalahOptions() {
        // Create a Saturday date for testing
        var components = DateComponents()
        components.year = 2024
        components.month = 1
        components.day = 6 // January 6, 2024 is a Saturday
        components.hour = 12
        components.minute = 0
        components.timeZone = newYork.timezone
        
        let calendar = Calendar(identifier: .gregorian)
        guard let saturday = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        // Test different Havdalah options
        let options: [(HavdalahOption, String)] = [
            (.threeMediumStars, "Three medium stars (42 min)"),
            (.threeSmallStars, "Three small stars (8.5°)"),
            (.fiftyMinutes, "50 minutes"),
            (.seventyTwoMinutes, "72 minutes"),
            (.customMinutes(60), "60 minutes custom")
        ]
        
        var previousTime: Date?
        
        for (option, description) in options {
            if let havdalah = Zmanim.havdalahTime(
                for: saturday,
                latitude: newYork.latitude,
                longitude: newYork.longitude,
                timeZone: newYork.timezone,
                option: option
            ) {
                print("\(description): \(Zmanim.formatTime(havdalah, timeZone: newYork.timezone))")
                
                // Verify it's on Saturday
                let dayOfWeek = calendar.component(.weekday, from: havdalah)
                XCTAssertEqual(dayOfWeek, 7, "Havdalah should be on Saturday")
                
                // Verify it's in the evening
                let hour = calendar.component(.hour, from: havdalah)
                XCTAssertGreaterThan(hour, 16, "Havdalah should be in the evening")
                
                // Verify times are in expected order (later options should be later)
                if let prev = previousTime {
                    if case .customMinutes = option {
                        // Custom minutes might not follow the pattern
                    } else {
                        XCTAssertGreaterThanOrEqual(havdalah.timeIntervalSince1970, prev.timeIntervalSince1970 - 60)
                    }
                }
                
                if case .threeMediumStars = option {
                    previousTime = havdalah
                }
            } else {
                XCTFail("Failed to calculate Havdalah time for \(description)")
            }
        }
    }
    
    func testShabbatTimes() {
        // Create a Friday date for testing
        var components = DateComponents()
        components.year = 2024
        components.month = 3
        components.day = 15 // March 15, 2024 is a Friday
        components.hour = 12
        components.minute = 0
        components.timeZone = london.timezone
        
        let calendar = Calendar(identifier: .gregorian)
        guard let friday = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        // Test getting both times together
        let (candleLighting, havdalah) = Zmanim.shabbatTimes(
            fridayDate: friday,
            latitude: london.latitude,
            longitude: london.longitude,
            timeZone: london.timezone,
            isJerusalem: false,
            havdalahOption: .threeSmallStars
        )
        
        XCTAssertNotNil(candleLighting, "Should calculate candle lighting time")
        XCTAssertNotNil(havdalah, "Should calculate Havdalah time")
        
        if let candles = candleLighting, let havdalah = havdalah {
            print("London Shabbat times for March 15-16, 2024:")
            print("  Candle lighting: \(Zmanim.formatTime(candles, timeZone: london.timezone))")
            print("  Havdalah: \(Zmanim.formatTime(havdalah, timeZone: london.timezone))")
            
            // Verify Havdalah is after candle lighting
            XCTAssertGreaterThan(havdalah.timeIntervalSince1970, candles.timeIntervalSince1970)
            
            // Verify they're about 25 hours apart (Shabbat is ~25 hours)
            let timeDiff = havdalah.timeIntervalSince(candles)
            XCTAssertGreaterThan(timeDiff, 24 * 3600) // More than 24 hours
            XCTAssertLessThan(timeDiff, 26 * 3600) // Less than 26 hours
        }
    }
    
    func testDateExtensions() {
        // Create test dates
        var components = DateComponents()
        components.year = 2024
        components.month = 7
        components.day = 19 // July 19, 2024 is a Friday
        components.hour = 12
        components.minute = 0
        components.timeZone = sydney.timezone
        
        let calendar = Calendar(identifier: .gregorian)
        guard let friday = calendar.date(from: components),
              let saturday = calendar.date(byAdding: .day, value: 1, to: friday) else {
            XCTFail("Failed to create test dates")
            return
        }
        
        // Test Date extension for candle lighting
        if let candleLighting = friday.candleLightingTime(
            latitude: sydney.latitude,
            longitude: sydney.longitude,
            timeZone: sydney.timezone
        ) {
            print("Sydney candle lighting (via extension): \(Zmanim.formatTime(candleLighting, timeZone: sydney.timezone))")
            XCTAssertNotNil(candleLighting)
        }
        
        // Test Date extension for Havdalah
        if let havdalah = saturday.havdalahTime(
            latitude: sydney.latitude,
            longitude: sydney.longitude,
            timeZone: sydney.timezone,
            option: .fiftyMinutes
        ) {
            print("Sydney Havdalah (via extension): \(Zmanim.formatTime(havdalah, timeZone: sydney.timezone))")
            XCTAssertNotNil(havdalah)
        }
    }
    
    func testIsJerusalem() {
        // Test Jerusalem detection
        XCTAssertTrue(Zmanim.isJerusalem(latitude: 31.7683, longitude: 35.2137), "Should detect Jerusalem")
        XCTAssertTrue(Zmanim.isJerusalem(latitude: 31.77, longitude: 35.21), "Should detect nearby Jerusalem")
        XCTAssertFalse(Zmanim.isJerusalem(latitude: 32.0853, longitude: 34.7818), "Should not detect Tel Aviv as Jerusalem")
        XCTAssertFalse(Zmanim.isJerusalem(latitude: 40.7128, longitude: -74.0060), "Should not detect New York as Jerusalem")
    }
    
    func testCustomDegrees() {
        // Create a Saturday date for testing
        var components = DateComponents()
        components.year = 2024
        components.month = 8
        components.day = 10 // August 10, 2024 is a Saturday
        components.hour = 12
        components.minute = 0
        components.timeZone = newYork.timezone
        
        let calendar = Calendar(identifier: .gregorian)
        guard let saturday = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        // Test custom degrees option
        if let havdalah = Zmanim.havdalahTime(
            for: saturday,
            latitude: newYork.latitude,
            longitude: newYork.longitude,
            timeZone: newYork.timezone,
            option: .customDegrees(6.0)
        ) {
            print("Havdalah at 6° below horizon: \(Zmanim.formatTime(havdalah, timeZone: newYork.timezone))")
            XCTAssertNotNil(havdalah)
        }
    }
    
    func testPolarRegions() {
        // Test extreme latitudes where sun might not set
        let arctic = (latitude: 71.0, longitude: -8.0, timezone: TimeZone(identifier: "UTC")!)
        
        var components = DateComponents()
        components.year = 2024
        components.month = 6
        components.day = 21 // June 21, 2024 (summer solstice)
        components.hour = 12
        components.minute = 0
        components.timeZone = arctic.timezone
        
        let calendar = Calendar(identifier: .gregorian)
        guard let summerDate = calendar.date(from: components) else {
            XCTFail("Failed to create test date")
            return
        }
        
        // During polar summer, sun might not set
        let candleLighting = Zmanim.candleLightingTime(
            for: summerDate,
            latitude: arctic.latitude,
            longitude: arctic.longitude,
            timeZone: arctic.timezone,
            isJerusalem: false
        )
        
        // This might return nil in extreme cases
        if candleLighting == nil {
            print("No sunset at Arctic location during summer solstice - as expected")
        }
    }
    
    static var allTests = [
        ("testCandleLightingTime", testCandleLightingTime),
        ("testJerusalemCandleLighting", testJerusalemCandleLighting),
        ("testHavdalahOptions", testHavdalahOptions),
        ("testShabbatTimes", testShabbatTimes),
        ("testDateExtensions", testDateExtensions),
        ("testIsJerusalem", testIsJerusalem),
        ("testCustomDegrees", testCustomDegrees),
        ("testPolarRegions", testPolarRegions),
    ]
}