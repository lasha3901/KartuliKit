// Dates and times: „2026 წლის 30 ნოემბერი, 14:30“.
// თარიღი და დრო: „2026 წლის 30 ნოემბერი, 14:30“.

import Foundation

/// How a date is written. / როგორ იწერება თარიღი.
public enum KartuliDateStyle: Sendable, Hashable, CaseIterable {
    /// „2026 წლის 30 ნოემბერი“ (default, as in official texts / ნაგულისხმევი, როგორც ოფიციალურ ტექსტებში)
    case long
    /// „30 ნოემბერი, 2026“ (as Apple's `ka_GE` long style / როგორც Apple-ის `ka_GE`)
    case dayMonthYear
}

extension Date {
    /// The date in Georgian, optionally with the time (24-hour, „09:05“).
    /// თარიღი ქართულად, სურვილისამებრ დროით (24-საათიანი, „09:05“).
    ///
    /// ```swift
    /// date.kartuliFormatted()                       // "2026 წლის 30 ნოემბერი"
    /// date.kartuliFormatted(includesTime: true)     // "2026 წლის 30 ნოემბერი, 14:30"
    /// date.kartuliFormatted(.dayMonthYear)          // "30 ნოემბერი, 2026"
    /// ```
    ///
    /// - Parameters:
    ///   - style: How the date is written. Default ``KartuliDateStyle/long``.
    ///     როგორ იწერება თარიღი. ნაგულისხმევად ``KartuliDateStyle/long``.
    ///   - includesTime: Adds „, 14:30“. Default `false`. / ამატებს „, 14:30“-ს. ნაგულისხმევად `false`.
    ///   - timeZone: The time zone of the day and time. Default `.current`. / დღისა და დროის სასაათო სარტყელი.
    /// - Returns: The date as text. / თარიღი ტექსტად.
    public func kartuliFormatted(
        _ style: KartuliDateStyle = .long,
        includesTime: Bool = false,
        timeZone: TimeZone = .current
    ) -> String {
        let parts = Self.calendar(timeZone).dateComponents([.year, .month, .day], from: self)
        let month = KartuliMonth(rawValue: parts.month ?? 1) ?? .january
        let day = parts.day ?? 1
        let year = parts.year ?? 1
        var text: String
        switch style {
        case .long: text = "\(year) წლის \(day) \(month.name())"
        case .dayMonthYear: text = "\(day) \(month.name()), \(year)"
        }
        if includesTime { text += ", " + kartuliTime(timeZone: timeZone) }
        return text
    }

    /// The time, 24-hour with a two-digit hour: „09:05“, „14:30“. No AM/PM.
    /// დრო, 24-საათიანი, ორნიშნა საათით: „09:05“, „14:30“. AM/PM არ გამოიყენება.
    ///
    /// - Parameter timeZone: The time zone. Default `.current`. / სასაათო სარტყელი. ნაგულისხმევად `.current`.
    /// - Returns: The time as text. / დრო ტექსტად.
    public func kartuliTime(timeZone: TimeZone = .current) -> String {
        let parts = Self.calendar(timeZone).dateComponents([.hour, .minute], from: self)
        return Self.twoDigits(parts.hour ?? 0) + ":" + Self.twoDigits(parts.minute ?? 0)
    }

    /// The month of this date. / ამ თარიღის თვე.
    ///
    /// ```swift
    /// date.kartuliMonth().name(.inside)  // "ნოემბერში"
    /// ```
    ///
    /// - Parameter timeZone: The time zone. Default `.current`. / სასაათო სარტყელი. ნაგულისხმევად `.current`.
    /// - Returns: The month. / თვე.
    public func kartuliMonth(timeZone: TimeZone = .current) -> KartuliMonth {
        KartuliMonth(rawValue: Self.calendar(timeZone).component(.month, from: self)) ?? .january
    }

    /// The weekday of this date. / ამ თარიღის კვირის დღე.
    ///
    /// - Parameter timeZone: The time zone. Default `.current`. / სასაათო სარტყელი. ნაგულისხმევად `.current`.
    /// - Returns: The weekday. / კვირის დღე.
    public func kartuliWeekday(timeZone: TimeZone = .current) -> KartuliWeekday {
        KartuliWeekday(rawValue: Self.calendar(timeZone).component(.weekday, from: self)) ?? .sunday
    }

    static func calendar(_ timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    private static func twoDigits(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}
