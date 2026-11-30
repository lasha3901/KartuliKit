// Relative time: „5 წუთის წინ“, „ხვალ“, „2 წელიწადში“. Works on Linux too.
// ფარდობითი დრო: „5 წუთის წინ“, „ხვალ“, „2 წელიწადში“. Linux-ზეც მუშაობს.

import Foundation
import KartuliNumbers

/// How numbers are written in relative times. / როგორ იწერება რიცხვები.
public enum KartuliNumberStyle: Sendable, Hashable, CaseIterable {
    /// „5 წუთის წინ“ (default / ნაგულისხმევი)
    case digits
    /// „ხუთი წუთის წინ“
    case words
}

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
        func phrase(_ value: Int, past pastForm: String, future futureForm: String) -> String {
            "\(number(value)) " + (past ? "\(pastForm) წინ" : futureForm)
        }

        if distance < 60 { return past ? "ახლახან" : "ახლავე" }
        if distance < 3600 { return phrase(Int(distance / 60), past: "წუთის", future: "წუთში") }
        if distance < 86400 { return phrase(Int(distance / 3600), past: "საათის", future: "საათში") }

        let calendar = Self.calendar(timeZone)
        let from = calendar.startOfDay(for: past ? self : reference)
        let to = calendar.startOfDay(for: past ? reference : self)
        let parts = calendar.dateComponents([.year, .month, .day], from: from, to: to)
        let days = max(1, calendar.dateComponents([.day], from: from, to: to).day ?? 1)
        if let years = parts.year, years >= 1 { return phrase(years, past: "წლის", future: "წელიწადში") }
        if let months = parts.month, months >= 1 { return phrase(months, past: "თვის", future: "თვეში") }
        switch days {
        case 1: return past ? "გუშინ" : "ხვალ"
        case 2: return past ? "გუშინწინ" : "ზეგ"
        case 3..<7: return phrase(days, past: "დღის", future: "დღეში")
        default: return phrase(days / 7, past: "კვირის", future: "კვირაში")
        }
    }
}
