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

        /// Creates options; every default is the confirmed behavior. / ქმნის პარამეტრებს; ნაგულისხმევები დადასტურებული ქცევაა.
        ///
        /// - Parameters:
        ///   - matchesPrefix: See ``matchesPrefix``. / იხ. ``matchesPrefix``.
        ///   - typoTolerance: See ``typoTolerance``. / იხ. ``typoTolerance``.
        ///   - matchesWordForms: See ``matchesWordForms``. / იხ. ``matchesWordForms``.
        public init(matchesPrefix: Bool = true, typoTolerance: TypoTolerance = .automatic, matchesWordForms: Bool = true) {
            self.matchesPrefix = matchesPrefix
            self.typoTolerance = typoTolerance
            self.matchesWordForms = matchesWordForms
        }
    }

    /// The options in use. / გამოყენებული პარამეტრები.
    public var options: Options

    /// Creates a search. / ქმნის ძებნას.
    ///
    /// ```swift
    /// let exact = KartuliSearch(options: .init(matchesPrefix: false, typoTolerance: .none))
    /// exact.matches("tbil", in: "თბილისი")  // false
    /// ```
    ///
    /// - Parameter options: The options. Default ``Options/init(matchesPrefix:typoTolerance:matchesWordForms:)``.
    ///   პარამეტრები. ნაგულისხმევად ``Options/init(matchesPrefix:typoTolerance:matchesWordForms:)``.
    public init(options: Options = Options()) {
        self.options = options
    }

    /// The search key of a text: one key per word, joined by spaces. It shows what search compares,
    /// for debugging or for an index of your own. ``matches(_:in:)`` and ``score(_:in:)`` take the original text.
    ///
    /// ტექსტის საძიებო გასაღები: სიტყვების გასაღებები ჰარით. აჩვენებს, რას ადარებს ძებნა: შესამოწმებლად
    /// ან საკუთარი ინდექსისთვის. ``matches(_:in:)`` და ``score(_:in:)`` თავდაპირველ ტექსტს იღებს.
    ///
    /// ```swift
    /// KartuliSearch().key(for: "ᲗᲑᲘᲚᲘᲡᲘ, ქუთაისი")  // "tbilisi kutaisi"
    /// ```
    ///
    /// - Parameter text: Any text. / ნებისმიერი ტექსტი.
    /// - Returns: The key. / გასაღები.
    public func key(for text: some StringProtocol) -> String {
        SearchKeys.words(text).map(SearchKeys.textKey).joined(separator: " ")
    }

    /// `true` if every query word matches a word of the text.
    /// `true`, თუ მოთხოვნის ყველა სიტყვა ტექსტის რომელიმე სიტყვას ემთხვევა.
    ///
    /// ```swift
    /// KartuliSearch().matches("bagrat", in: "ბაგრატის ტაძარი")  // true
    /// ```
    ///
    /// - Parameters:
    ///   - query: What the user typed. / რაც მომხმარებელმა აკრიფა.
    ///   - text: The text to search in. / ტექსტი, რომელშიც ვეძებთ.
    /// - Returns: `true` for a match. / `true`, თუ ემთხვევა.
    public func matches(_ query: some StringProtocol, in text: some StringProtocol) -> Bool {
        score(query, in: text) != nil
    }

    /// How well the query matches the text: 1.0 exact, lower for prefixes and typos, `nil` for no match.
    /// An empty query matches everything with 1.0.
    ///
    /// რამდენად ემთხვევა მოთხოვნა ტექსტს: 1.0 ზუსტი, ნაკლები prefix-ისა და შეცდომისთვის, `nil` - არა.
    /// ცარიელი მოთხოვნა ყველაფერს 1.0-ით ემთხვევა.
    ///
    /// Each query word gets the score of its best text word: exact 1.0, prefix 0.9, another noun form 0.85,
    /// typos 0.8 - 0.1 per typo, typos inside a prefix 0.7 - 0.1 per typo. A query of several words gets the
    /// average, and every word must match.
    ///
    /// მოთხოვნის თითოეული სიტყვა საუკეთესო ტექსტის სიტყვის ქულას იღებს: ზუსტი 1.0, prefix 0.9, სახელის სხვა
    /// ფორმა 0.85, შეცდომები 0.8 - 0.1 თითოზე, შეცდომები prefix-ში 0.7 - 0.1 თითოზე. რამდენიმესიტყვიანი
    /// მოთხოვნა საშუალოს იღებს და ყველა სიტყვა უნდა დაემთხვეს.
    ///
    /// ```swift
    /// let search = KartuliSearch()
    /// search.score("baghdati", in: "ბაღდათი")  // 1.0
    /// search.score("baghd", in: "ბაღდათი")     // 0.9
    /// search.score("batumi", in: "ბაღდათი")    // nil
    /// ```
    ///
    /// - Parameters:
    ///   - query: What the user typed. / რაც მომხმარებელმა აკრიფა.
    ///   - text: The text to search in. / ტექსტი, რომელშიც ვეძებთ.
    /// - Returns: A score in 0...1, or `nil`. / ქულა 0...1, ან `nil`.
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
    ///
    /// - Parameter query: What the user typed. / რაც მომხმარებელმა აკრიფა.
    /// - Returns: `true` for a match. / `true`, თუ ემთხვევა.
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
    ///
    /// - Parameters:
    ///   - query: What the user typed. / რაც მომხმარებელმა აკრიფა.
    ///   - search: The search to use. Default ``KartuliSearch/init(options:)``. / გამოსაყენებელი ძებნა.
    ///   - text: The text of an element to search in. / ელემენტის ტექსტი, რომელშიც ვეძებთ.
    /// - Returns: The matching elements, best first. / შესაბამისი ელემენტები, საუკეთესო პირველი.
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
/// The values: SharedRules.generated.swift, from `rules/data/search/scoring.json`.
/// მნიშვნელობები: SharedRules.generated.swift, `rules/data/search/scoring.json`-იდან.
enum SearchScores {}
