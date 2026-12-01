// Relative time: „5 წუთის წინ“, „ხვალ“, „2 წელიწადში“. Works on Linux too.
// ფარდობითი დრო: „5 წუთის წინ“, „ხვალ“, „2 წელიწადში“. Linux-ზეც მუშაობს.

import Foundation
import KartuliNumbers

extension Date {
    /// How long ago or how soon this date is, compared with `reference`.
    /// რამდენი ხნის წინ ან რამდენ ხანში არის ეს თარიღი `reference`-თან შედარებით.
    ///
    /// | | past / წარსული | future / მომავალი |
    /// |---|---|---|
    /// | < 1 min | ახლახან | ახლავე |
    /// | minutes | 5 წუთის წინ | 5 წუთში |
    /// | hours | 1 საათის წინ | 2 საათში |
    /// | 1 day | გუშინ | ხვალ |
    /// | 2 days | გუშინწინ | ზეგ |
    /// | days | 3 დღის წინ | 3 დღეში |
    /// | weeks | 2 კვირის წინ | 2 კვირაში |
    /// | months | 2 თვის წინ | 2 თვეში |
    /// | years | 2 წლის წინ | 2 წელიწადში |
    ///
    /// Under 24 hours counts minutes and hours; from 24 hours on, calendar days in `timeZone`.
    /// 24 საათამდე ითვლება წუთები და საათები; 24 საათიდან - კალენდარული დღეები `timeZone`-ში.
    ///
    /// ```swift
    /// fiveMinutesAgo.kartuliRelative()                  // "5 წუთის წინ"
    /// fiveMinutesAgo.kartuliRelative(numbers: .words)   // "ხუთი წუთის წინ"
    /// inTwoYears.kartuliRelative(numbers: .words)       // "ორ წელიწადში"
    /// ```
    ///
    /// - Parameters:
    ///   - reference: The date to compare with. Default now. / შესადარებელი თარიღი. ნაგულისხმევად ახლა.
    ///   - numbers: Digits („5 წუთის წინ“) or words („ხუთი წუთის წინ“). Default `.digits`.
    ///     ციფრები ან სიტყვები. ნაგულისხმევად ციფრები.
    ///   - timeZone: The time zone for calendar days. Default `.current`. / სასაათო სარტყელი კალენდარული დღეებისთვის.
    /// - Returns: The phrase. / ფრაზა.
    public func kartuliRelative(
        to reference: Date = Date(),
        numbers: KartuliNumberStyle = .digits,
        timeZone: TimeZone = .current
    ) -> String {
        let seconds = timeIntervalSince(reference)
        let past = seconds < 0
        let distance = abs(seconds)
        func number(_ value: Int) -> String {
            guard numbers == .words, var words = value.kartuliWords else { return "\(value)" }
            // Future: the number loses its final ი before -ში (ორ წელიწადში, ხუთ წუთში, რვა წუთში).
            // მომავალი: რიცხვს -ში-ს წინ ბოლო ი ეკვეცება (ორ წელიწადში, ხუთ წუთში, რვა წუთში).
            if !past, words.hasSuffix("ი") { words.removeLast() }
            return words
        }
        func phrase(_ value: Int, _ unit: RelativeWords.Pair) -> String {
            "\(number(value)) " + (past ? "\(unit.past) \(RelativeWords.ago)" : unit.future)
        }

        if distance < 60 { return past ? RelativeWords.underAMinute.past : RelativeWords.underAMinute.future }
        if distance < 3600 { return phrase(Int(distance / 60), RelativeWords.minute) }
        if distance < 86400 { return phrase(Int(distance / 3600), RelativeWords.hour) }

        let calendar = Self.calendar(timeZone)
        let from = calendar.startOfDay(for: past ? self : reference)
        let to = calendar.startOfDay(for: past ? reference : self)
        let parts = calendar.dateComponents([.year, .month, .day], from: from, to: to)
        let days = max(1, calendar.dateComponents([.day], from: from, to: to).day ?? 1)
        if let years = parts.year, years >= 1 { return phrase(years, RelativeWords.year) }
        if let months = parts.month, months >= 1 { return phrase(months, RelativeWords.month) }
        switch days {
        case 1: return past ? RelativeWords.oneDay.past : RelativeWords.oneDay.future
        case 2: return past ? RelativeWords.twoDays.past : RelativeWords.twoDays.future
        case 3..<7: return phrase(days, RelativeWords.day)
        default: return phrase(days / 7, RelativeWords.week)
        }
    }
}

/// Words for relative time. / ფარდობითი დროის სიტყვები.
///
/// The words: SharedRules.generated.swift, from `rules/data/dates/relative-time.json`.
/// სიტყვები: SharedRules.generated.swift, `rules/data/dates/relative-time.json`-იდან.
enum RelativeWords {
    typealias Pair = (past: String, future: String)
}
