// Search keys for text and query words.
// საძიებო გასაღებები ტექსტისა და მოთხოვნის სიტყვებისთვის.
//
// A key is lowercase Latin: Georgian is romanized with the National System without apostrophes.
// So aspirate/ejective pairs are equal in search (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ): without a dictionary we
// cannot tell which one the user meant, so both match (Lasha, 2026-11-29).
//
// გასაღები lowercase ლათინურია: ქართული რომანიზდება ეროვნული სისტემით, აპოსტროფების გარეშე.
// ამიტომ ძებნაში თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ: ლექსიკონის გარეშე ვერ გავიგებთ, რომელი იგულისხმა
// მომხმარებელმა, ამიტომ ორივე ემთხვევა (Lasha, 2026-11-29).

import KartuliCore
import KartuliTranslit

enum SearchKeys {
    /// The key of one text word. / ტექსტის ერთი სიტყვის გასაღები.
    static func textKey(_ word: some StringProtocol) -> String {
        word.kartuliNormalized([.mtavruliToMkhedruli, .khutsuriToMkhedruli, .removeInvisibles])
            .kartuliRomanized(.national)
            .lowercased()
    }

    /// Splits text into words: runs of letters and digits. / ტექსტს სიტყვებად ყოფს: ასოები და ციფრები.
    static func words(_ text: some StringProtocol) -> [Substring] {
        let string = String(text).kartuliNormalized([.removeInvisibles])
        return string.split { !($0.isLetter || $0.isNumber) }
    }

    // `digraphs`, `singles`, `maxVariants`: SharedRules.generated.swift, from `rules/data/search/query-letters.json`.
    // ცხრილები: SharedRules.generated.swift, `rules/data/search/query-letters.json`-იდან.

    /// All keys a query word can stand for. / ყველა გასაღები, რაც მოთხოვნის სიტყვამ შეიძლება ნიშნოს.
    static func queryKeys(_ word: some StringProtocol) -> [String] {
        let characters = Array(word)
        var fragments: [[String]] = []
        var index = 0
        while index < characters.count {
            let character = characters[index]
            if character == "'" || character == "\u{2019}" {
                index += 1
                continue
            }
            if character.isGeorgianLetter {
                fragments.append([textKey(String(character))])
                index += 1
                continue
            }
            if index + 1 < characters.count {
                let pair = String(characters[index...index + 1]).lowercased()
                if let options = digraphs[pair] {
                    fragments.append(options)
                    index += 2
                    continue
                }
            }
            if let options = singles[character] {
                fragments.append(options)
            } else if let lower = character.lowercased().first, let options = singles[lower] {
                fragments.append(options)
            } else {
                fragments.append([character.lowercased()])
            }
            index += 1
        }
        var keys = [""]
        for options in fragments {
            var next: [String] = []
            for key in keys {
                for option in options where next.count < maxVariants {
                    next.append(key + option)
                }
            }
            keys = next
        }
        var seen = Set<String>()
        return keys.filter { seen.insert($0).inserted }
    }
}
