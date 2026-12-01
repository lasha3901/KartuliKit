// Generated from rules/data/format/price.json, rules/data/format/phone-number.json by swift/Tools/RulesGenerator.
// Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
// გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.

import KartuliNumbers

extension KartuliMoney.Currency {
    /// Currency signs. / ვალუტის ნიშნები.
    static let symbols: [KartuliMoney.Currency: String] = [
        .dollar: "$", .euro: "€", .lari: "₾",
    ]
}

extension KartuliPhoneNumber {
    /// Digit groups, joined with spaces. / ციფრების ჯგუფები, ჰარით გაყოფილი.
    static let groups = (
        mobile: [3, 2, 2, 2],
        landlineTwoDigitArea: [2, 1, 2, 2, 2],
        landlineThreeDigitArea: [3, 2, 2, 2]
    )
}
