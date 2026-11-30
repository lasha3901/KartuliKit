// Search Georgian text however the query is typed.
// ქართული ტექსტის ძებნა, როგორც არ უნდა აიკრიფოს მოთხოვნა.

import KartuliCore

/// Georgian-aware search: Georgian, Mtavruli, official Latin, keyboard-layout Latin, prefixes and typos.
///
/// ქართულის მცოდნე ძებნა: ქართული, მთავრული, ოფიციალური ლათინური, განლაგების ლათინური, prefix და შეცდომები.
///
/// ```swift
/// let search = KartuliSearch()
/// search.matches("tbil", in: "თბილისი")         // true
/// search.matches("saqartvelo", in: "საქართველო") // true
/// search.matches("xachapuri", in: "ხაჭაპური")    // true
/// ```
public struct KartuliSearch: Sendable {
    /// How many typos are forgiven. / რამდენი შეცდომა ეპატიება.
    public enum TypoTolerance: Sendable, Hashable {
        /// Exact (or prefix) only. / მხოლოდ ზუსტი (ან prefix).
        case none
        /// By word length: 1-3 letters 0, 4-7 letters 1, 8 or more 2. The default.
        /// სიტყვის სიგრძით: 1-3 ასო - 0, 4-7 ასო - 1, 8+ - 2. ნაგულისხმევი.
        case automatic
        /// At most this many. / მაქსიმუმ ამდენი.
        case maximum(Int)

        func limit(forWordLength length: Int) -> Int {
            switch self {
            case .none: 0
            case .automatic: SearchScores.automaticTypos.first { length >= $0.minLength }?.typos ?? 0
            case .maximum(let value): max(0, value)
            }
        }
    }

    /// Search options. / ძებნის პარამეტრები.
    public struct Options: Sendable, Hashable {
        /// A query word may match the start of a text word ("tbil" → თბილისი). Default `true`.
        /// მოთხოვნის სიტყვა ტექსტის სიტყვის დასაწყისს ემთხვევა („tbil“ → თბილისი). ნაგულისხმევად `true`.
        public var matchesPrefix: Bool
        /// Forgiven typos. Default `.automatic`. / ნაპატიები შეცდომები. ნაგულისხმევად `.automatic`.
        public var typoTolerance: TypoTolerance
        /// Other forms of the same noun match: „თბილისში“ → თბილისი, „იანვარში“ → იანვრის, „ფაილებში“ → ფაილი.
        /// Uses the confirmed Grammar rules; stems shorter than 3 letters are not used. Default `true` (S1-S4).
        ///
        /// ერთი სახელის სხვა ფორმებიც ემთხვევა: „თბილისში“ → თბილისი, „იანვარში“ → იანვრის, „ფაილებში“ → ფაილი.
        /// დადასტურებული Grammar-ის წესებით; 3 ასოზე მოკლე ფუძე არ გამოიყენება. ნაგულისხმევად `true` (S1-S4).
        public var matchesWordForms: Bool

        public init(matchesPrefix: Bool = true, typoTolerance: TypoTolerance = .automatic, matchesWordForms: Bool = true) {
            self.matchesPrefix = matchesPrefix
            self.typoTolerance = typoTolerance
            self.matchesWordForms = matchesWordForms
        }
    }

    /// The options in use. / გამოყენებული პარამეტრები.
    public var options: Options

    /// Creates a search. / ქმნის ძებნას.
    public init(options: Options = Options()) {
        self.options = options
    }

    /// The search key of a text: one key per word, joined by spaces. Store it to search faster.
    ///
    /// ტექსტის საძიებო გასაღები: სიტყვების გასაღებები ჰარით. შეინახე სწრაფი ძებნისთვის.
    ///
    /// ```swift
    /// KartuliSearch().key(for: "ᲗᲑᲘᲚᲘᲡᲘ, ქუთაისი")  // "tbilisi kutaisi"
    /// ```
    public func key(for text: some StringProtocol) -> String {
        SearchKeys.words(text).map(SearchKeys.textKey).joined(separator: " ")
    }

    /// `true` if every query word matches a word of the text.
    /// `true`, თუ მოთხოვნის ყველა სიტყვა ტექსტის რომელიმე სიტყვას ემთხვევა.
    public func matches(_ query: some StringProtocol, in text: some StringProtocol) -> Bool {
        score(query, in: text) != nil
    }

    /// How well the query matches the text: 1.0 exact, lower for prefixes and typos, `nil` for no match.
    /// An empty query matches everything with 1.0.
    ///
    /// რამდენად ემთხვევა მოთხოვნა ტექსტს: 1.0 ზუსტი, ნაკლები prefix-ისა და შეცდომისთვის, `nil` - არა.
    /// ცარიელი მოთხოვნა ყველაფერს 1.0-ით ემთხვევა.
    public func score(_ query: some StringProtocol, in text: some StringProtocol) -> Double? {
        // Apostrophes (ejective marks) are dropped, so "ts'q'alt'ubo" stays one word.
        // აპოსტროფები (მკვეთრის ნიშანი) იშლება, რომ "ts'q'alt'ubo" ერთ სიტყვად დარჩეს.
        let queryWords = SearchKeys.words(String(query).filter { $0 != "'" && $0 != "\u{2019}" })
        guard !queryWords.isEmpty else { return SearchScores.exact }
        let textKeys = SearchKeys.words(text).map { Array(SearchKeys.textKey($0).unicodeScalars) }
        guard !textKeys.isEmpty else { return nil }
        let textStems: [Set<String>] = options.matchesWordForms
            ? textKeys.map { WordForms.stems(ofKey: String(String.UnicodeScalarView($0))) } : []
        var total = 0.0
        for word in queryWords {
            let variants = SearchKeys.queryKeys(word).map { Array($0.unicodeScalars) }
            let limit = options.typoTolerance.limit(forWordLength: word.count)
            var best: Double?
            for textKey in textKeys {
                for variant in variants {
                    if let value = wordScore(variant, textKey, limit: limit), value > (best ?? -1) {
                        best = value
                    }
                }
            }
            if options.matchesWordForms, (best ?? 0) < WordForms.score {
                // Another form of the same noun (S1-S4). / იმავე სახელის სხვა ფორმა (S1-S4).
                let queryStems = variants.reduce(into: Set<String>()) {
                    $0.formUnion(WordForms.stems(ofKey: String(String.UnicodeScalarView($1))))
                }
                if textStems.contains(where: { !$0.isDisjoint(with: queryStems) }) { best = WordForms.score }
            }
            guard let best else { return nil }
            total += best
        }
        return total / Double(queryWords.count)
    }

    private func wordScore(_ query: [Unicode.Scalar], _ text: [Unicode.Scalar], limit: Int) -> Double? {
        if query == text { return SearchScores.exact }
        if options.matchesPrefix, text.starts(with: query) { return SearchScores.prefix }
        guard limit > 0 else { return nil }
        let full = EditDistance.distance(query, text, limit: limit)
        if full <= limit { return SearchScores.typo.base - SearchScores.typo.step * Double(full) }
        if options.matchesPrefix, text.count > query.count {
            // A typo inside a prefix: compare with text prefixes of about the same length.
            // შეცდომა prefix-ში: შედარება ტექსტის თითქმის იმავე სიგრძის დასაწყისებთან.
            var bestDistance = limit + 1
            for length in max(1, query.count - limit)...min(text.count, query.count + limit) {
                bestDistance = min(bestDistance, EditDistance.distance(query, Array(text.prefix(length)), limit: limit))
            }
            if bestDistance <= limit {
                return SearchScores.typoInPrefix.base - SearchScores.typoInPrefix.step * Double(bestDistance)
            }
        }
        return nil
    }
}

extension StringProtocol {
    /// `true` if the query matches this text with the default ``KartuliSearch``.
    /// `true`, თუ მოთხოვნა ამ ტექსტს ნაგულისხმევი ``KartuliSearch``-ით ემთხვევა.
    ///
    /// ```swift
    /// "საგზაო შემთხვევა".kartuliMatches("sagzao")  // true
    /// ```
    public func kartuliMatches(_ query: some StringProtocol) -> Bool {
        KartuliSearch().matches(query, in: self)
    }
}

extension Sequence {
    /// The elements that match the query, best first; equal scores keep their order.
    ///
    /// მოთხოვნის შესაბამისი ელემენტები, საუკეთესო პირველი; თანაბარი ქულისას რიგი რჩება.
    ///
    /// ```swift
    /// ["თბილისი", "ქუთაისი", "წყალტუბო"].kartuliSearch("wyaltubo") { $0 }  // ["წყალტუბო"]
    /// ```
    public func kartuliSearch(
        _ query: some StringProtocol,
        using search: KartuliSearch = KartuliSearch(),
        by text: (Element) -> String
    ) -> [Element] {
        enumerated()
            .compactMap { item -> (offset: Int, element: Element, score: Double)? in
                search.score(query, in: text(item.element)).map { (item.offset, item.element, $0) }
            }
            .sorted { $0.score != $1.score ? $0.score > $1.score : $0.offset < $1.offset }
            .map(\.element)
    }
}

/// Scores and typo limits. / ქულები და შეცდომების ზღვრები.
///
/// Shared source: `rules/data/search/scoring.json`; a test compares them.
/// საერთო წყარო: `rules/data/search/scoring.json`; ტესტი ადარებს.
enum SearchScores {
    static let exact = 1.0
    static let prefix = 0.9
    static let wordForm = 0.85
    static let typo = (base: 0.8, step: 0.1)
    static let typoInPrefix = (base: 0.7, step: 0.1)
    /// Typos forgiven by `.automatic`, by query word length; the first row that fits.
    /// `.automatic`-ის ნაპატიები შეცდომები სიტყვის სიგრძით; პირველი შესაფერისი რიგი.
    static let automaticTypos: [(minLength: Int, typos: Int)] = [(8, 2), (4, 1), (0, 0)]
}
