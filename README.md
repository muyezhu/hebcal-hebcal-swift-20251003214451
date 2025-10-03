# hebcal-swift

Hebcal is a perpetual Jewish Calendar. This library converts between
Hebrew and Gregorian dates, generates lists of Jewish holidays for
any year (past, present or future), and calculates Shabbat candle
lighting and Havdalah times.

Hebcal was created in 1992 by Danny Sadinoff as a Unix/Linux program
written in C, inspired by similar functionality written in Emacs
Lisp. This Swift implementation was released in 2021 by
Michael J. Radwin.

## Features

- Hebrew/Gregorian date conversion
- Jewish holiday calculation
- Torah portion (parsha) lookup
- Daf Yomi and Mishna Yomi cycles
- **Shabbat candle lighting and Havdalah times** (NEW)
- Hebrew numerals
- Localization support

## Basic Usage

```swift
import Foundation
import Hebcal

let now = Date()
let hdate = HDate(date: now, calendar: .current)

print(hdate.render(lang: TranslationLang.en))

let sedra = Sedra(year: hdate.yy, il: false)
let parsha = sedra.lookup(hdate: hdate, lang: TranslationLang.en)

print(parsha)
```

## Shabbat Times (Zmanim)

Calculate candle lighting and Havdalah times based on location:

```swift
import Foundation
import Hebcal

// Location coordinates and timezone
let nyLat = 40.7128
let nyLon = -74.0060
let nyTZ = TimeZone(identifier: "America/New_York")!

// Get Shabbat times for a Friday
let friday = Date() // Should be a Friday
let (candleLighting, havdalah) = Zmanim.shabbatTimes(
    fridayDate: friday,
    latitude: nyLat,
    longitude: nyLon,
    timeZone: nyTZ,
    isJerusalem: false,
    havdalahOption: .threeSmallStars
)

if let candles = candleLighting {
    print("Candle lighting: \(Zmanim.formatTime(candles, timeZone: nyTZ))")
}

if let havdalah = havdalah {
    print("Havdalah: \(Zmanim.formatTime(havdalah, timeZone: nyTZ))")
}
```

### Candle Lighting Times

- Default: 18 minutes before sunset
- Jerusalem: 40 minutes before sunset (automatically detected or can be specified)

### Havdalah Options

The library supports multiple traditions for calculating the end of Shabbat:

- `.threeMediumStars` - Sun 7°5′ below horizon (~42 minutes after sunset) - Conservative practice
- `.threeSmallStars` - Sun 8.5° below horizon - Common Orthodox practice  
- `.fiftyMinutes` - Fixed 50 minutes after sunset - Rabbi Moshe Feinstein's ruling
- `.seventyTwoMinutes` - Fixed 72 minutes after sunset - Rabbeinu Tam's opinion
- `.customMinutes(Int)` - Custom number of minutes after sunset
- `.customDegrees(Double)` - Custom degrees below horizon

### Date Extensions

For convenience, you can also use Date extensions:

```swift
// Get candle lighting time for a Friday
let candleLighting = friday.candleLightingTime(
    latitude: lat,
    longitude: lon,
    timeZone: tz
)

// Get Havdalah time for a Saturday
let havdalah = saturday.havdalahTime(
    latitude: lat,
    longitude: lon,
    timeZone: tz,
    option: .threeSmallStars
)
```

## Installation

Add this package to your Swift project using Swift Package Manager:

```swift
dependencies: [
    .package(url: "https://github.com/hebcal/hebcal-swift.git", from: "1.0.0")
]
```
