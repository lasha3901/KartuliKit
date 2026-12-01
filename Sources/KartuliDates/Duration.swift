// Durations: „1 საათი, 5 წუთი და 30 წამი“, „1 სთ 5 წთ 30 წმ“.
// ხანგრძლივობა: „1 საათი, 5 წუთი და 30 წამი“, „1 სთ 5 წთ 30 წმ“.

/// How a duration is written. / როგორ იწერება ხანგრძლივობა.
public enum KartuliDurationStyle: Sendable, Hashable, CaseIterable {
    /// „2 დღე, 3 საათი და 5 წუთი“ (default / ნაგულისხმევი)
    case full
    /// „2 დღ 3 სთ 5 წთ“ for narrow places / ვიწრო ადგილისთვის
    case short
}

/// Writes a number of seconds as days, hours, minutes and seconds. Zero parts are left out, the noun stays
/// singular after a number (2 საათი). Fractions of a second are dropped; the sign is ignored.
///
/// წამების რაოდენობას წერს დღეებად, საათებად, წუთებად და წამებად. ნულოვანი ნაწილები გამოტოვებულია,
/// რიცხვის შემდეგ არსებითი სახელი მხოლობითშია (2 საათი). წამის ნაწილები იკარგება; ნიშანი არ ითვლება.
///
/// ```swift
/// kartuliDuration(seconds: 3930)                 // "1 საათი, 5 წუთი და 30 წამი"
/// kartuliDuration(seconds: 7200)                 // "2 საათი"
/// kartuliDuration(seconds: 3930, style: .short)  // "1 სთ 5 წთ 30 წმ"
/// ```
///
/// - Parameters:
///   - seconds: The duration in seconds. / ხანგრძლივობა წამებში.
///   - style: Full words or short units. Default ``KartuliDurationStyle/full``.
///     სრული სიტყვები ან მოკლე ერთეულები. ნაგულისხმევად ``KartuliDurationStyle/full``.
/// - Returns: The duration as text. / ხანგრძლივობა ტექსტად.
public func kartuliDuration(seconds: Double, style: KartuliDurationStyle = .full) -> String {
    let total = seconds.isFinite ? Int(abs(seconds).rounded(.down)) : 0
    var rest = total
    let units: [(value: Int, full: String, short: String)] = DurationUnits.all.map { unit in
        defer { rest %= unit.seconds }
        return (rest / unit.seconds, unit.full, unit.short)
    }
    var parts = units.filter { $0.value > 0 }
    if parts.isEmpty { parts = [units[3]] }
    switch style {
    case .short:
        return parts.map { "\($0.value) \($0.short)" }.joined(separator: " ")
    case .full:
        let words = parts.map { "\($0.value) \($0.full)" }
        guard words.count > 1 else { return words[0] }
        return words.dropLast().joined(separator: ", ") + " \(DurationUnits.joiner) " + words[words.count - 1]
    }
}

/// Duration units, largest first. / ხანგრძლივობის ერთეულები, უდიდესიდან.
///
/// The units: SharedRules.generated.swift, from `rules/data/dates/duration.json`.
/// ერთეულები: SharedRules.generated.swift, `rules/data/dates/duration.json`-იდან.
enum DurationUnits {}
