// Latin → Georgian with the word list: „gamarjoba“ → „გამარჯობა“, „kudi“ → „ქუდი“.
// ლათინურიდან ქართულად სიტყვების სიით: „gamarjoba“ → „გამარჯობა“, „kudi“ → „ქუდი“.
//
// Rules D1-D5 (Lasha, 2026-12-01), see docs/API-v1.1-Dictionary.md.
// წესები D1-D5 (ლაშა, 2026-12-01), იხ. docs/API-v1.1-Dictionary.md.

extension StringProtocol {
    /// Turns Georgian typed in Latin letters into Georgian script. Each Latin word becomes the most frequent Georgian word
    /// whose letters fit it; a word that is not in the list is converted letter by letter
    /// (t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ).
    ///
    /// ლათინური ასოებით აკრეფილ ქართულს გადაიყვანს ქართულ ასოებზე. თითოეული ლათინური სიტყვა ხდება ყველაზე ხშირი ქართული სიტყვა,
    /// რომელიც ასოებით ერგება; სიაში არმყოფი სიტყვა ასო-ასო გადადის (t→თ, k→ქ, p→პ, ch→ჩ, ts→ც, tch→ჭ, f→ფ).
    ///
    /// ```swift
    /// "gamarjoba, rogor xar?".kartuliFromInformalLatin()  // "გამარჯობა, როგორ ხარ?"
    /// "kudi".kartuliFromInformalLatin()                   // "ქუდი"
    /// "tbilisshi".kartuliFromInformalLatin()              // "თბილისში"
    /// "axali iPhone".kartuliFromInformalLatin()           // "ახალი iPhone"
    /// ```
    ///
    /// Georgian text, digits, spaces and punctuation stay as they are. A Latin word with a digit or with a
    /// capital letter after the first one (`iPhone`, `MP3`, `OK`) stays Latin (D3). Capitals that are Shift letters
    /// on the Georgian keyboard (C J R S T W Z) are read as those letters when the word is in the list
    /// (`mSvenieri` → მშვენიერი).
    ///
    /// ქართული ტექსტი, ციფრები, გამოტოვებები და პუნქტუაცია არ იცვლება. ლათინური სიტყვა ციფრით ან დიდი ასოთი
    /// პირველის შემდეგ (`iPhone`, `MP3`, `OK`) ლათინურად რჩება (D3). დიდი ასოები, რომლებიც ქართულ განლაგებაზე
    /// Shift-ის ასოებია (C J R S T W Z), ისე იკითხება, თუ სიტყვა სიაშია (`mSvenieri` → მშვენიერი).
    ///
    /// - Parameter dictionary: The word list. Default ``KartuliWordList/shared``.
    ///   სიტყვების სია. ნაგულისხმევად ``KartuliWordList/shared``.
    public func kartuliFromInformalLatin(dictionary: KartuliWordList = .shared) -> String {
        var result = ""
        var word: [Unicode.Scalar] = []
        func flush() {
            guard !word.isEmpty else { return }
            result += InformalLatin.convert(word, dictionary: dictionary)
            word.removeAll(keepingCapacity: true)
        }
        for scalar in unicodeScalars {
            if InformalLatin.isWordScalar(scalar) {
                word.append(scalar)
            } else {
                flush()
                result.unicodeScalars.append(scalar)
            }
        }
        flush()
        return result
    }

    /// Georgian words that this one Latin word can be, most frequent first.
    ///
    /// ქართული სიტყვები, რომლებიც ეს ერთი ლათინური სიტყვა შეიძლება იყოს, ყველაზე ხშირი პირველი.
    ///
    /// ```swift
    /// "kudi".kartuliInformalCandidates()   // ["ქუდი", "კუდი"]
    /// "chiti".kartuliInformalCandidates()  // ["ჩიტი", "ჩითი"]
    /// "lashasoft".kartuliInformalCandidates()  // [] - not in the list / სიაში არ არის
    /// ```
    ///
    /// - Parameters:
    ///   - limit: The most candidates returned. Default 5. / მაქსიმალური რაოდენობა. ნაგულისხმევად 5.
    ///   - dictionary: The word list. Default ``KartuliWordList/shared``.
    ///     სიტყვების სია. ნაგულისხმევად ``KartuliWordList/shared``.
    /// - Returns: Words from the list only; empty when nothing fits.
    ///   მხოლოდ სიის სიტყვები; ცარიელი, თუ არაფერი ერგება.
    public func kartuliInformalCandidates(limit: Int = 5, dictionary: KartuliWordList = .shared) -> [String] {
        let scalars = Array(unicodeScalars)
        guard limit > 0, !scalars.isEmpty, scalars.allSatisfy(InformalLatin.isWordScalar) else { return [] }
        return InformalLatin.candidates(scalars, dictionary: dictionary).prefix(limit).map(dictionary.form(at:))
    }
}

/// The letter table and the search over the word list. / ასოების ცხრილი და ძებნა სიაში.
enum InformalLatin {
    /// ASCII letters and digits make a word. / სიტყვას ქმნის ASCII ასოები და ციფრები.
    static func isWordScalar(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A: true
        default: false
        }
    }

    static func isUppercase(_ scalar: Unicode.Scalar) -> Bool { (0x41...0x5A).contains(scalar.value) }
    static func isDigit(_ scalar: Unicode.Scalar) -> Bool { (0x30...0x39).contains(scalar.value) }

    /// Capitals that are Shift letters on the Georgian keyboard (S = შ). / დიდი ასოები, რომლებიც ქართულ განლაგებაზე Shift-ის ასოებია.
    static func isShiftLetter(_ scalar: Unicode.Scalar) -> Bool { "CJRSTWZ".unicodeScalars.contains(scalar) }

    /// Georgian letters (UTF-8) for the units starting at `index`: (Latin length, letters), longest first.
    /// ქართული ასოები (UTF-8) `index`-ზე დაწყებული ერთეულებისთვის: (ლათინური სიგრძე, ასოები), გრძელი პირველი.
    static func options(_ word: [Unicode.Scalar], at index: Int) -> [(length: Int, letters: [[UInt8]])] {
        var result: [(Int, [[UInt8]])] = []
        for length in stride(from: 3, through: 2, by: -1) where index + length <= word.count {
            var key = ""
            for scalar in word[index..<index + length] { key.unicodeScalars.append(lowercased(scalar)) }
            if let letters = utf8Units[key] { result.append((length, letters)) }
        }
        let single = Character(word[index])
        if let letters = utf8Singles[single] ?? utf8Singles[Character(lowercased(word[index]))] {
            result.append((1, letters))
        }
        return result
    }

    static func lowercased(_ scalar: Unicode.Scalar) -> Unicode.Scalar {
        isUppercase(scalar) ? Unicode.Scalar(scalar.value + 0x20)! : scalar
    }

    static let utf8Units: [String: [[UInt8]]] = InformalLetters.units.mapValues { $0.map { Array($0.utf8) } }
    static let utf8Singles: [Character: [[UInt8]]] = InformalLetters.singles.mapValues { $0.map { Array($0.utf8) } }

    /// Indexes of all fitting forms, most frequent first (ties: code point order).
    /// ყველა შესაფერისი ფორმის ინდექსი, ყველაზე ხშირი პირველი (თანაბრისას: კოდური წერტილებით).
    static func candidates(_ word: [Unicode.Scalar], dictionary: KartuliWordList) -> [Int] {
        var found = Set<Int>()
        var prefix: [UInt8] = []
        func walk(_ index: Int) {
            if index == word.count {
                if let form = dictionary.index(of: prefix) { found.insert(form) }
                return
            }
            for option in options(word, at: index) {
                for letter in option.letters {
                    prefix.append(contentsOf: letter)
                    if dictionary.hasPrefix(prefix) { walk(index + option.length) }
                    prefix.removeLast(letter.count)
                }
            }
        }
        walk(0)
        return found.sorted { a, b in
            let (countA, countB) = (dictionary.count(at: a), dictionary.count(at: b))
            return countA != countB ? countA > countB : a < b
        }
    }

    /// One Latin word → Georgian (D2, D3). / ერთი ლათინური სიტყვა → ქართული.
    static func convert(_ word: [Unicode.Scalar], dictionary: KartuliWordList) -> String {
        var latin: String {
            var latin = ""
            latin.unicodeScalars.append(contentsOf: word)
            return latin
        }
        let inner = word.dropFirst()
        if word.contains(where: isDigit) || inner.contains(where: { isUppercase($0) && !isShiftLetter($0) }) {
            return latin
        }
        if let best = candidates(word, dictionary: dictionary).first { return dictionary.form(at: best) }
        // Only Shift letters inside (mSvenieri) but no list word: stays Latin (iTunes).
        // შიგნით მხოლოდ Shift-ის ასოები (mSvenieri), მაგრამ სიაში არ არის: ლათინურად რჩება (iTunes).
        if inner.contains(where: isUppercase) { return latin }
        // Not in the list: letter by letter, longest unit first, first letter of each (D2).
        // სიაში არ არის: ასო-ასო, ჯერ გრძელი ერთეული, თითოეულის პირველი ასო (D2).
        var bytes: [UInt8] = []
        var index = 0
        while index < word.count {
            if let option = options(word, at: index).first {
                bytes += option.letters[0]
                index += option.length
            } else {
                bytes += Array(String(Character(word[index])).utf8)
                index += 1
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }
}

/// Latin → Georgian letters from `rules/data/dictionary/informal-letters.json` (generated).
/// ლათინური → ქართული ასოები `rules/data/dictionary/informal-letters.json`-იდან (გენერირებული).
enum InformalLetters {}
