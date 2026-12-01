// Generates `swift/Sources/<Module>/SharedRules.generated.swift` from `rules/data/<module>/*.json`.
// აგენერირებს `swift/Sources/<Module>/SharedRules.generated.swift`-ს `rules/data/<module>/*.json`-იდან.
//
// The JSON is the only place where rules change; the library never reads JSON at run time.
// წესები მხოლოდ JSON-ში იცვლება; ბიბლიოთეკა JSON-ს გაშვებისას არ კითხულობს.

import Foundation

// MARK: - Input / შემავალი

/// The repository root: the first argument that is not a flag, or the current directory.
/// რეპოზიტორიის ფესვი: პირველი არგუმენტი, რომელიც flag არ არის, ან მიმდინარე საქაღალდე.
let arguments = CommandLine.arguments.dropFirst()
let root = URL(fileURLWithPath: arguments.first { !$0.hasPrefix("--") } ?? FileManager.default.currentDirectoryPath)
let checkOnly = arguments.contains("--check")

struct GeneratorError: Error, CustomStringConvertible {
    let description: String
}

/// A JSON value with typed accessors that fail with the path. / JSON მნიშვნელობა ტიპიანი წვდომით.
struct JSON {
    let value: Any
    let path: String

    subscript(_ key: String) -> JSON {
        get throws {
            guard let object = value as? [String: Any], let member = object[key] else {
                throw GeneratorError(description: "\(path): missing \"\(key)\"")
            }
            return JSON(value: member, path: path + "." + key)
        }
    }

    func has(_ key: String) -> Bool { (value as? [String: Any])?[key] != nil }

    var string: String {
        get throws {
            guard let string = value as? String else { throw GeneratorError(description: "\(path): not a string") }
            return string
        }
    }

    var int: Int {
        get throws {
            guard let number = value as? NSNumber, let int = Int(exactly: number.doubleValue) else {
                throw GeneratorError(description: "\(path): not an integer")
            }
            return int
        }
    }

    var double: Double {
        get throws {
            guard let number = value as? NSNumber else { throw GeneratorError(description: "\(path): not a number") }
            return number.doubleValue
        }
    }

    var bool: Bool {
        get throws {
            guard let number = value as? NSNumber else { throw GeneratorError(description: "\(path): not a boolean") }
            return number.boolValue
        }
    }

    var array: [JSON] {
        get throws {
            guard let array = value as? [Any] else { throw GeneratorError(description: "\(path): not an array") }
            return array.enumerated().map { JSON(value: $0.element, path: "\(path)[\($0.offset)]") }
        }
    }

    /// Members sorted by key, so the output does not depend on the JSON order.
    /// წევრები გასაღებით დალაგებული, რომ შედეგი JSON-ის რიგზე არ იყოს დამოკიდებული.
    var members: [(key: String, value: JSON)] {
        get throws {
            guard let object = value as? [String: Any] else { throw GeneratorError(description: "\(path): not an object") }
            return object.keys.sorted().map { ($0, JSON(value: object[$0]!, path: path + "." + $0)) }
        }
    }

    var strings: [String] { get throws { try array.map { try $0.string } } }
    var ints: [Int] { get throws { try array.map { try $0.int } } }
}

func load(_ path: String) throws -> JSON {
    let url = root.appendingPathComponent("rules/data/\(path).json")
    let data = try Data(contentsOf: url)
    return JSON(value: try JSONSerialization.jsonObject(with: data), path: path)
}

// MARK: - Swift output / Swift-ის კოდი

/// A Swift string literal; invisible characters are written as `\u{...}`.
/// Swift-ის სტრიქონის ლიტერალი; უხილავი სიმბოლოები `\u{...}`-ით იწერება.
func literal(_ text: String) -> String {
    var result = "\""
    for scalar in text.unicodeScalars {
        switch scalar {
        case "\\": result += "\\\\"
        case "\"": result += "\\\""
        default:
            let visible = scalar == " " || (scalar.value >= 0x21 && scalar.value < 0x7F)
                || (scalar.value >= 0xA1 && !scalar.properties.isWhitespace
                    && scalar.properties.generalCategory != .format
                    && scalar.properties.generalCategory != .control)
            result += visible ? String(scalar) : "\\u{\(String(scalar.value, radix: 16, uppercase: true))}"
        }
    }
    return result + "\""
}

func list(_ items: [String], indent: String = "        ", perLine: Int = 8) -> String {
    guard !items.isEmpty else { return "[]" }
    var lines: [String] = []
    var index = 0
    while index < items.count {
        lines.append(indent + items[index..<min(index + perLine, items.count)].joined(separator: ", ") + ",")
        index += perLine
    }
    return "[\n" + lines.joined(separator: "\n") + "\n" + indent.dropLast(4) + "]"
}

func formCase(_ id: String) -> String { id == "for" ? ".`for`" : "." + id }

func header(_ sources: [String]) -> String {
    """
    // Generated from \(sources.map { "rules/data/\($0).json" }.joined(separator: ", ")) by swift/Tools/RulesGenerator.
    // Do not edit: change the JSON and run `swift run --package-path swift/Tools/RulesGenerator rules-generator`.
    // გენერირებულია swift/Tools/RulesGenerator-ით. არ შეცვალო: შეცვალე JSON და გაუშვი ზემოთ მოცემული ბრძანება.


    """
}

// MARK: - Modules / მოდულები

func translit() throws -> String {
    let romanization = try load("translit/romanization")
    func entries(_ key: String) throws -> String {
        try list(romanization[key].array.map { item in
            let ejective = item.has("ejective") ? try item["ejective"].bool : false
            return "\(try literal(item["georgian"].string)): Entry(latin: \(try literal(item["latin"].string)), isEjective: \(ejective))"
        }, perLine: 1)
    }
    let keyboard = try load("translit/keyboard-georgian-qwerty")
    func keys(_ key: String) throws -> String {
        try list(keyboard[key].members.map { "\(literal($0.key)): \(try literal($0.value.string))" })
    }
    return header(["translit/romanization", "translit/keyboard-georgian-qwerty"]) + """
    extension KartuliRomanization {
        /// The 33 letters of the modern alphabet. / თანამედროვე ანბანის 33 ასო.
        static let table: [Unicode.Scalar: Entry] = \(try entries("letters"))

        /// Archaic and extra letters, by pronunciation. ⚠️ Provisional.
        /// არქაული და დამატებითი ასოები, გამოთქმით. ⚠️ წინასწარია.
        static let archaic: [Unicode.Scalar: Entry] = \(try entries("archaic"))
    }

    extension KeyboardLayout {
        /// Unshifted keys. / კლავიშები Shift-ის გარეშე.
        static let unshifted: [Character: Character] = \(try keys("unshifted"))

        /// Keys that give a different letter with Shift. / კლავიშები, რომლებიც Shift-ით სხვა ასოს იძლევა.
        static let shifted: [Character: Character] = \(try keys("shifted"))
    }

    """
}

func numbers() throws -> String {
    let cardinal = try load("numbers/cardinal")
    let money = try load("numbers/money")
    let alphabetic = try load("numbers/alphabetic-numerals")
    let scales = try cardinal["scales"].array.map { "(\(try $0["value"].int), \(try literal($0["stem"].string)))" }
    func letters(_ key: String) throws -> String {
        "Array(\(literal(try alphabetic[key].strings.joined())))"
    }
    let currencies = try money["currencies"].members.map {
        "\(formCase($0.key)): (major: \(try literal($0.value["major"].string)), minor: \(try literal($0.value["minor"].string)))"
    }
    let maximum = try cardinal["maximum"].int
    return header(["numbers/cardinal", "numbers/money", "numbers/alphabetic-numerals"]) + """
    extension GeorgianNumerals {
        /// 0...19
        static let basic = \(list(try cardinal["basic"].strings.map(literal), perLine: 5))
        /// Stems of 20, 40, 60, 80 (without the final ი). / 20, 40, 60, 80-ის ფუძეები (ბოლო ი-ს გარეშე).
        static let twentiesStems = \(list(try cardinal["twentiesStems"].strings.map(literal)))
        /// Stems of 100...900. / 100...900-ის ფუძეები.
        static let hundredsStems = \(list(try cardinal["hundredsStems"].strings.map(literal), perLine: 5))
        /// Scale words, stems, largest first. / თანრიგები, ფუძეები, უდიდესიდან.
        static let scales: [(value: Int, stem: String)] = \(list(scales, perLine: 2))
        /// The largest number with words. / უდიდესი რიცხვი სიტყვებით.
        static let maximum = \(maximum)
    }

    extension KartuliMoney.Currency {
        /// Unit names. / ერთეულების სახელები.
        static let unitNames: [KartuliMoney.Currency: (major: String, minor: String)] = \(list(currencies, perLine: 1))
    }

    extension AlphabeticNumerals {
        /// Index 0 is the value 1, 10, 100 or 1000. / ინდექსი 0 არის 1, 10, 100 ან 1000.
        static let units = \(try letters("units"))
        static let tens = \(try letters("tens"))
        static let hundreds = \(try letters("hundreds"))
        static let thousands = \(try letters("thousands"))
        static let tenThousand: Character = \(literal(try alphabetic["tenThousand"].string))
    }

    """
}

func dates() throws -> String {
    let months = try load("dates/months")
    let weekdays = try load("dates/weekdays")
    let relative = try load("dates/relative-time")
    let duration = try load("dates/duration")
    func rows(_ json: JSON, _ key: String, _ fields: [String]) throws -> String {
        try list(json[key].array.map { row in
            "(" + (try fields.map { try literal(row[$0].string) }).joined(separator: ", ") + ")"
        }, perLine: 1)
    }
    func pair(_ json: JSON) throws -> String { "(\(try literal(json["past"].string)), \(try literal(json["future"].string)))" }
    let units = try relative["units"]
    let durationUnits = try duration["units"].array.map {
        "(\(try $0["seconds"].int), \(try literal($0["full"].string)), \(try literal($0["short"].string)))"
    }
    return header(["dates/months", "dates/weekdays", "dates/relative-time", "dates/duration"]) + """
    extension KartuliMonth {
        /// January first: nominative, -ის, -ს, -ში, -მდე, -დან. / იანვრიდან.
        static let table: [(String, String, String, String, String, String)] = \(try rows(months, "months", ["nominative", "genitive", "dative", "inside", "until", "from"]))
    }

    extension KartuliWeekday {
        /// Sunday first: nominative, -ის, -ს, -ობით, -მდე, -დან. / კვირიდან.
        static let table: [(String, String, String, String, String, String)] = \(try rows(weekdays, "weekdays", ["nominative", "genitive", "dative", "recurring", "until", "from"]))
    }

    extension RelativeWords {
        static let ago = \(literal(try relative["ago"].string))
        static let underAMinute: Pair = \(try pair(relative["underAMinute"]))
        static let oneDay: Pair = \(try pair(relative["oneDay"]))
        static let twoDays: Pair = \(try pair(relative["twoDays"]))
        static let minute: Pair = \(try pair(units["minute"]))
        static let hour: Pair = \(try pair(units["hour"]))
        static let day: Pair = \(try pair(units["day"]))
        static let week: Pair = \(try pair(units["week"]))
        static let month: Pair = \(try pair(units["month"]))
        static let year: Pair = \(try pair(units["year"]))
    }

    extension DurationUnits {
        /// Largest first. / უდიდესიდან.
        static let all: [(seconds: Int, full: String, short: String)] = \(list(durationUnits, perLine: 1))
        static let joiner = \(literal(try duration["joiner"].string))
    }

    """
}

func format() throws -> String {
    let price = try load("format/price")
    let phone = try load("format/phone-number")
    let symbols = try price["symbols"].members.map { "\(formCase($0.key)): \(try literal($0.value.string))" }
    let groups = try phone["groups"]
    return header(["format/price", "format/phone-number"]) + """
    import KartuliNumbers

    extension KartuliMoney.Currency {
        /// Currency signs. / ვალუტის ნიშნები.
        static let symbols: [KartuliMoney.Currency: String] = \(list(symbols))
    }

    extension KartuliPhoneNumber {
        /// Digit groups, joined with spaces. / ციფრების ჯგუფები, ჰარით გაყოფილი.
        static let groups = (
            mobile: \(try groups["mobile"].ints),
            landlineTwoDigitArea: \(try groups["landlineTwoDigitArea"].ints),
            landlineThreeDigitArea: \(try groups["landlineThreeDigitArea"].ints)
        )
    }

    """
}

func grammar() throws -> String {
    let nouns = try load("grammar/nouns")
    let adjectives = try load("grammar/adjectives")
    let stems = try load("grammar/noun-stems")
    func rule(_ json: JSON) throws -> String {
        "FormRule(.\(try json["base"].string), \(try literal(json["ending"].string)))"
    }
    func rules(_ json: JSON, indent: String) throws -> String {
        let order = try nouns["forms"].strings
        let items = try order.map { "\(formCase($0)): \(try rule(json[$0]))" }
        return list(items, indent: indent, perLine: 3)
    }
    let classes = try nouns["classes"].array.map { item in
        let letters = try item["finalLetters"].strings.map(literal).joined(separator: ", ")
        return """
            NounClass(
                    id: \(literal(try item["id"].string)), finalLetters: [\(letters)], plural: \(try rule(item["plural"])),
                    forms: \(try rules(item["forms"], indent: "                "))
                )
        """
    }
    let attached = try nouns["attached"]
    let attachedEndings = try nouns["forms"].strings.map { "\(formCase($0)): \(try literal(attached["endings"][$0].string))" }
    let known = try nouns["knownStems"].members.map { "\(literal($0.key)): \(try literal($0.value.string))" }
    return header(["grammar/nouns", "grammar/adjectives", "grammar/noun-stems"]) + """
    extension NounTables {
        static let classes: [NounClass] = [
    \(classes.map { "    " + $0 + "," }.joined(separator: "\n"))
        ]

        /// Latin words and numbers: „iPhone-ზე“. / ლათინური სიტყვები და რიცხვები.
        static let attachedSeparator = \(literal(try attached["separator"].string))
        static let attachedPlural = \(literal(try attached["plural"].string))
        static let attachedEndings: [KartuliNounForm: String] = \(list(attachedEndings, perLine: 4))

        /// Stems confirmed by a native speaker (months). / დადასტურებული ფუძეები (თვეები).
        static let knownStems: [String: String] = \(list(known, perLine: 1))

        /// Adjectives before a noun (A1-A3). / ზედსართავები სახელის წინ (A1-A3).
        static let adjectiveChangingFinalLetter: Character = \(literal(try adjectives["changingFinalLetter"].string))
        static let adjectiveForms: [KartuliNounForm: FormRule] = \(try rules(adjectives["forms"], indent: "        "))

        /// Stems for search (G8, S1-S4). / ფუძეები ძებნისთვის.
        static let formEndings: [String] = \(list(try stems["formEndings"].strings.map(literal)))
        static let pluralMarker = \(literal(try stems["pluralMarker"].string))
        static let droppedFinalVowels: [String] = \(list(try stems["droppedFinalVowels"].strings.map(literal)))
        static let minimumStemLength = \(try stems["minimumStemLength"].int)
    }

    """
}

func search() throws -> String {
    let letters = try load("search/query-letters")
    let scoring = try load("search/scoring")
    func options(_ json: JSON) throws -> String { "[" + (try json.strings.map(literal)).joined(separator: ", ") + "]" }
    let digraphs = try letters["digraphs"].members.map { "\(literal($0.key)): \(try options($0.value))" }
    let singles = try letters["singles"].members.map { "\(literal($0.key)): \(try options($0.value))" }
    let typos = try scoring["automaticTypos"].array.map { "(\(try $0["minLength"].int), \(try $0["typos"].int))" }
    func number(_ value: Double) -> String { String(value) }
    return header(["search/query-letters", "search/scoring"]) + """
    extension SearchKeys {
        /// Latin digraphs, read as one sound. / ლათინური ორასოიანი ბგერები.
        static let digraphs: [String: [String]] = \(list(digraphs, perLine: 4))

        /// Alternatives for one typed character. / აკრეფილი ასოს ვარიანტები.
        static let singles: [Character: [String]] = \(list(singles, perLine: 4))

        /// The most variants built for one query word. / ერთი სიტყვის ვარიანტების მაქსიმუმი.
        static let maxVariants = \(try letters["maxVariants"].int)
    }

    extension SearchScores {
        static let exact = \(number(try scoring["exact"].double))
        static let prefix = \(number(try scoring["prefix"].double))
        static let wordForm = \(number(try scoring["wordForm"].double))
        static let typo = (base: \(number(try scoring["typo"]["base"].double)), step: \(number(try scoring["typo"]["step"].double)))
        static let typoInPrefix = (base: \(number(try scoring["typoInPrefix"]["base"].double)), step: \(number(try scoring["typoInPrefix"]["step"].double)))
        /// Typos forgiven by `.automatic`, by query word length; the first row that fits.
        /// `.automatic`-ის ნაპატიები შეცდომები სიტყვის სიგრძით; პირველი შესაფერისი რიგი.
        static let automaticTypos: [(minLength: Int, typos: Int)] = [\(typos.joined(separator: ", "))]
    }

    """
}

func dictionary() throws -> String {
    let letters = try load("dictionary/informal-letters")
    func options(_ json: JSON) throws -> String { "[" + (try json.strings.map(literal)).joined(separator: ", ") + "]" }
    let units = try letters["units"].members.map { "\(literal($0.key)): \(try options($0.value))" }
    let singles = try letters["singles"].members.map { "\(literal($0.key)): \(try options($0.value))" }
    return header(["dictionary/informal-letters"]) + """
    extension InformalLetters {
        /// Multi-letter units, matched case-insensitively. / რამდენიმეასოიანი ერთეულები, რეგისტრის გარეშე.
        static let units: [String: [String]] = \(list(units, perLine: 4))

        /// One typed character, exact first, then lowercase. / ერთი სიმბოლო, ჯერ ზუსტად, მერე lowercase.
        static let singles: [Character: [String]] = \(list(singles, perLine: 4))
    }

    """
}

func typography() throws -> String {
    let quotes = try load("typography/quotes")
    return header(["typography/quotes"]) + """
    extension GeorgianQuotes {
        static let open: Character = \(literal(try quotes["open"].string))
        static let close: Character = \(literal(try quotes["close"].string))
    }

    """
}

func core() throws -> String {
    let scripts = try load("core/scripts")
    func hex(_ text: String) throws -> String {
        guard UInt32(text, radix: 16) != nil else { throw GeneratorError(description: "core/scripts: bad hex \(text)") }
        return "0x" + text.uppercased()
    }
    let order = ["mkhedruli", "mtavruli", "asomtavruli", "nuskhuri", "latin", "cyrillic"]
    let cases = try order.map { name in
        let ranges = try scripts["scripts"][name].array.map { range -> String in
            let bounds = try range.strings
            guard bounds.count == 2 else { throw GeneratorError(description: "core/scripts.\(name): a range needs 2 values") }
            return bounds[0] == bounds[1] ? try hex(bounds[0]) : "\(try hex(bounds[0]))...\(try hex(bounds[1]))"
        }
        return "        case \(ranges.joined(separator: ", ")): .\(name)"
    }
    let invisibles = try scripts["invisibles"].strings.map(hex)
    return header(["core/scripts"]) + """
    extension Unicode.Scalar {
        /// The script whose Unicode range holds this scalar. Latin and Cyrillic still need a letter check.
        /// დამწერლობა, რომლის Unicode დიაპაზონშიც არის ეს სიმბოლო. ლათინურსა და კირილიცას ასოს შემოწმებაც სჭირდება.
        var scriptRange: KartuliScript? {
            switch value {
    \(cases.joined(separator: "\n"))
            default: nil
            }
        }
    }

    extension String {
        /// Invisible characters removed by normalization. / ნორმალიზაციის მიერ წაშლილი უხილავი სიმბოლოები.
        static let invisibles: Set<UInt32> = [\(invisibles.joined(separator: ", "))]
    }

    """
}

// MARK: - Run / გაშვება

let outputs: [(module: String, make: () throws -> String)] = [
    ("KartuliCore", core),
    ("KartuliTranslit", translit),
    ("KartuliNumbers", numbers),
    ("KartuliDates", dates),
    ("KartuliFormat", format),
    ("KartuliGrammar", grammar),
    ("KartuliSearch", search),
    ("KartuliTypography", typography),
    ("KartuliDictionary", dictionary),
]

var outdated: [String] = []
do {
    for output in outputs {
        let path = "swift/Sources/\(output.module)/SharedRules.generated.swift"
        let url = root.appendingPathComponent(path)
        let text = try output.make()
        let current = try? String(contentsOf: url, encoding: .utf8)
        guard current != text else { continue }
        if checkOnly {
            outdated.append(path)
        } else {
            try text.write(to: url, atomically: true, encoding: .utf8)
            print("wrote \(path)")
        }
    }
} catch {
    FileHandle.standardError.write(Data("error: \(error)\n".utf8))
    exit(1)
}
if !outdated.isEmpty {
    let message = "error: out of date, run `swift run --package-path swift/Tools/RulesGenerator rules-generator`: "
        + outdated.joined(separator: ", ") + "\n"
    FileHandle.standardError.write(Data(message.utf8))
    exit(1)
}
