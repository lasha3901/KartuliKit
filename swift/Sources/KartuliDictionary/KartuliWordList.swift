// The Georgian word list with frequencies, loaded once from the bundled `words.tsv`.
// ქართული სიტყვების სია სიხშირეებით, ერთხელ იტვირთება `words.tsv`-დან.
//
// Data: Hunspell ka (MIT; GeoWordsDatabase MIT, Crúbadán CC-BY 4.0) and Irakli's frequency list (MIT).
// See NOTICE and rules/data/dictionary/README.md.
// მონაცემები: Hunspell ka და ირაკლის სიხშირის სია. იხ. NOTICE და rules/data/dictionary/README.md.
//
// Foundation is allowed in this module: it reads a bundled resource.
// Foundation ამ მოდულში დასაშვებია: ის კითხულობს resource ფაილს.

import Foundation

/// About 200 000 Georgian word forms with how often each one is used.
///
/// დაახლოებით 200 000 ქართული სიტყვის ფორმა, თითოეულის სიხშირით.
///
/// ```swift
/// KartuliWordList.shared.contains("ქუდი")       // true
/// KartuliWordList.shared.frequency(of: "ქუდი")  // 4561
/// ```
///
/// Loading takes a moment and about 10 MB of memory, so it happens on the first use of ``shared``.
/// ჩატვირთვას ცოტა დრო და დაახლოებით 10 MB მეხსიერება სჭირდება, ამიტომ ხდება ``shared``-ის პირველ გამოყენებაზე.
public final class KartuliWordList: Sendable {
    /// The bundled word list. / ჩაშენებული სიტყვების სია.
    public static let shared = KartuliWordList(tsv: loadBundledWords())

    /// The `words.tsv` bytes: `form<TAB>count` lines sorted by UTF-8 bytes (= code points).
    /// `words.tsv`-ის ბაიტები: `form<TAB>count` ხაზები, დალაგებული UTF-8 ბაიტებით (= კოდური წერტილებით).
    private let bytes: [UInt8]
    /// Where each line starts in ``bytes``. / სად იწყება თითოეული ხაზი.
    private let starts: [Int32]
    /// Where each form ends (the tab or the line end). / სად მთავრდება თითოეული ფორმა (tab ან ხაზის ბოლო).
    private let ends: [Int32]

    /// The number of word forms. / სიტყვის ფორმების რაოდენობა.
    public var count: Int { starts.count }

    /// Reads `form<TAB>count` lines sorted by UTF-8 bytes.
    /// კითხულობს `form<TAB>count` ხაზებს, დალაგებულს UTF-8 ბაიტებით.
    init(tsv: [UInt8]) {
        var starts: [Int32] = []
        var ends: [Int32] = []
        tsv.withUnsafeBufferPointer { buffer in
            var lineStart = 0
            var formEnd: Int? = nil
            for index in 0..<buffer.count {
                switch buffer[index] {
                case 0x09 where formEnd == nil:
                    formEnd = index
                case 0x0A:
                    if index > lineStart {
                        starts.append(Int32(lineStart))
                        ends.append(Int32(formEnd ?? index))
                    }
                    lineStart = index + 1
                    formEnd = nil
                default:
                    break
                }
            }
            if buffer.count > lineStart {
                starts.append(Int32(lineStart))
                ends.append(Int32(formEnd ?? buffer.count))
            }
        }
        self.bytes = tsv
        self.starts = starts
        self.ends = ends
    }

    /// `true` if the word list has this exact form.
    ///
    /// `true`, თუ სიაში ზუსტად ეს ფორმაა.
    ///
    /// ```swift
    /// KartuliWordList.shared.contains("თბილისში")  // true
    /// ```
    public func contains(_ form: some StringProtocol) -> Bool {
        index(of: Array(form.utf8)) != nil
    }

    /// How many times the form was seen in the frequency list; `0` for a form only in Hunspell,
    /// `nil` if the form is not in the list.
    ///
    /// რამდენჯერ შეგვხვდა ფორმა სიხშირის სიაში; `0` - ფორმა მხოლოდ Hunspell-შია, `nil` - სიაში არ არის.
    ///
    /// ```swift
    /// KartuliWordList.shared.frequency(of: "ქუდი")  // 4561
    /// KartuliWordList.shared.frequency(of: "კუდი")  // 2173
    /// ```
    public func frequency(of form: some StringProtocol) -> Int? {
        index(of: Array(form.utf8)).map(count(at:))
    }

    // MARK: - Lookup / ძებნა

    /// The count after the tab; `0` if there is none. / რიცხვი tab-ის შემდეგ; `0`, თუ არ არის.
    func count(at index: Int) -> Int {
        var number = 0
        var position = Int(ends[index]) + 1
        while position < bytes.count, bytes[position] >= 0x30, bytes[position] <= 0x39 {
            number = number * 10 + Int(bytes[position] - 0x30)
            position += 1
        }
        return number
    }

    func form(at index: Int) -> String {
        String(decoding: bytes[Int(starts[index])..<Int(ends[index])], as: UTF8.self)
    }

    /// The index of the exact form. / ზუსტი ფორმის ინდექსი.
    func index(of form: [UInt8]) -> Int? {
        let index = lowerBound(form)
        guard index < count, compare(index, form) == 0, length(index) == form.count else { return nil }
        return index
    }

    /// `true` if some form starts with `prefix`. / `true`, თუ რომელიმე ფორმა `prefix`-ით იწყება.
    func hasPrefix(_ prefix: [UInt8]) -> Bool {
        let index = lowerBound(prefix)
        guard index < count, length(index) >= prefix.count else { return false }
        let start = Int(starts[index])
        for offset in 0..<prefix.count where bytes[start + offset] != prefix[offset] { return false }
        return true
    }

    private func length(_ index: Int) -> Int { Int(ends[index] - starts[index]) }

    /// Compares the form at `index` with `other` (bytes, then length).
    /// ადარებს `index`-ზე მდგომ ფორმას `other`-თან.
    private func compare(_ index: Int, _ other: [UInt8]) -> Int {
        let start = Int(starts[index])
        let length = length(index)
        for offset in 0..<min(length, other.count) {
            let a = bytes[start + offset]
            let b = other[offset]
            if a != b { return a < b ? -1 : 1 }
        }
        return length == other.count ? 0 : (length < other.count ? -1 : 1)
    }

    /// The first index whose form is not less than `key`. / პირველი ინდექსი, რომლის ფორმა `key`-ზე ნაკლები არ არის.
    private func lowerBound(_ key: [UInt8]) -> Int {
        var low = 0
        var high = count
        while low < high {
            let middle = (low + high) / 2
            if compare(middle, key) < 0 { low = middle + 1 } else { high = middle }
        }
        return low
    }
}

/// Reads the bundled `words.tsv`; an empty list if it is missing.
/// კითხულობს ჩაშენებულ `words.tsv`-ს; ცარიელი სია, თუ ფაილი არ არის.
private func loadBundledWords() -> [UInt8] {
    guard let url = bundledWordsURL, let data = try? Data(contentsOf: url)
    else { return [] }
    return [UInt8](data)
}

/// Where the bundled `words.tsv` is. / სად არის ჩაშენებული `words.tsv`.
let bundledWordsURL = Bundle.module.url(forResource: "words", withExtension: "tsv")
