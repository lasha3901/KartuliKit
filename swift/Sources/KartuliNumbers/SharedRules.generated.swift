// Generated from rules/data/numbers/cardinal.json, rules/data/numbers/money.json, rules/data/numbers/alphabetic-numerals.json by swift/Tools/RulesGenerator.
// Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
// გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.

extension GeorgianNumerals {
    /// 0...19
    static let basic = [
        "ნული", "ერთი", "ორი", "სამი", "ოთხი",
        "ხუთი", "ექვსი", "შვიდი", "რვა", "ცხრა",
        "ათი", "თერთმეტი", "თორმეტი", "ცამეტი", "თოთხმეტი",
        "თხუთმეტი", "თექვსმეტი", "ჩვიდმეტი", "თვრამეტი", "ცხრამეტი",
    ]
    /// Stems of 20, 40, 60, 80 (without the final ი). / 20, 40, 60, 80-ის ფუძეები (ბოლო ი-ს გარეშე).
    static let twentiesStems = [
        "ოც", "ორმოც", "სამოც", "ოთხმოც",
    ]
    /// Stems of 100...900. / 100...900-ის ფუძეები.
    static let hundredsStems = [
        "ას", "ორას", "სამას", "ოთხას", "ხუთას",
        "ექვსას", "შვიდას", "რვაას", "ცხრაას",
    ]
    /// Scale words, stems, largest first. / თანრიგები, ფუძეები, უდიდესიდან.
    static let scales: [(value: Int, stem: String)] = [
        (1000000000000, "ტრილიონ"), (1000000000, "მილიარდ"),
        (1000000, "მილიონ"), (1000, "ათას"),
    ]
    /// The largest number with words. / უდიდესი რიცხვი სიტყვებით.
    static let maximum = 999999999999999
}

extension KartuliMoney.Currency {
    /// Unit names. / ერთეულების სახელები.
    static let unitNames: [KartuliMoney.Currency: (major: String, minor: String)] = [
        .dollar: (major: "დოლარი", minor: "ცენტი"),
        .euro: (major: "ევრო", minor: "ცენტი"),
        .lari: (major: "ლარი", minor: "თეთრი"),
    ]
}

extension AlphabeticNumerals {
    /// Index 0 is the value 1, 10, 100 or 1000. / ინდექსი 0 არის 1, 10, 100 ან 1000.
    static let units = Array("აბგდევზჱთ")
    static let tens = Array("იკლმნჲოპჟ")
    static let hundreds = Array("რსტჳფქღყშ")
    static let thousands = Array("ჩცძწჭხჴჯჰ")
    static let tenThousand: Character = "ჵ"
}
