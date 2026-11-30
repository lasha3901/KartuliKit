# KartuliTypography v0.2 - API design / API დიზაინი

Status: **implemented** (en dash rule provisional) / სტატუსი: **დაწერილია** (en dash - წინასწარი)

Goal: check and fix Georgian typography in UI strings - quotes, hyphen/dash, word count - and report issues in a form
that `kartuli-lint` (v0.2) can reuse.
მიზანი: ქართული ტიპოგრაფიის შემოწმება და გასწორება UI სტრიქონებში (ბრჭყალები, დეფისი/ტირე, სიტყვების თვლა) და
შეცდომების ისეთი ფორმით დაბრუნება, რომ `kartuli-lint`-მა გამოიყენოს.

Principles as in v0.1: `StringProtocol` extensions, no Foundation, `Sendable`, bilingual docs, every rule tested
with real examples, **no rule without Lasha's confirmation**.

---

## 1. Quotes / ბრჭყალები

```swift
extension StringProtocol {
    /// Wraps the text in Georgian quotes: „თბილისი“.
    func kartuliQuoted() -> String

    /// Replaces "…", “…”, «…» (and ❓ '…') with „…“ where the text is Georgian.
    func fixingKartuliQuotes() -> String
}
```

```swift
"თბილისი".kartuliQuoted()                        // "„თბილისი“"
"ფილმი \"ჯარისკაცის მამა\"".fixingKartuliQuotes()  // "ფილმი „ჯარისკაცის მამა“"
```

## 2. Hyphen and dash / დეფისი და ტირე

```swift
extension StringProtocol {
    /// Replaces em dash (—) and ❓ en dash (–) with a hyphen, with spaces where it separates parts of a sentence.
    func fixingKartuliDashes() -> String
}
```

```swift
"თბილისი — საქართველოს დედაქალაქი".fixingKartuliDashes()  // "თბილისი - საქართველოს დედაქალაქი"
"iPhone-ის ეკრანი".fixingKartuliDashes()                 // unchanged / უცვლელი
```

## 3. Word count / სიტყვების თვლა

```swift
extension StringProtocol {
    var kartuliWordCount: Int
    var kartuliWords: [SubSequence]      // ❓ name clash with KartuliNumbers.kartuliWords - maybe `kartuliWordTokens`
}
"iPhone-ის ეკრანი 6.1 დიუმია".kartuliWordCount   // ❓ Q6
```

## 4. Issues for the linter / შეცდომები linter-ისთვის

```swift
public struct TypographyIssue: Sendable, Hashable {
    public enum Kind: Sendable { case straightQuotes, foreignQuotes, unbalancedQuotes, emDash, enDash, dashSpacing }
    public let kind: Kind
    public let range: Range<String.Index>
    public let suggestion: String
}

extension StringProtocol {
    var kartuliTypographyIssues: [TypographyIssue]
    func kartuliTypographyFixed(_ options: TypographyOptions = .default) -> String   // all fixes at once
}

public struct TypographyOptions: OptionSet { static let quotes, dashes; static let `default`: [.quotes, .dashes] }
```

`kartuli-lint` will run `kartuliTypographyIssues` on every Georgian string in `.xcstrings` / `.strings` / `.json`.
`kartuli-lint` ამას გაუშვებს ყველა ქართულ სტრიქონზე.

---

## Decisions (Lasha, 2026-11-29) / გადაწყვეტილებები

- **Q1-Q2.** Quotes „ (U+201E) and “ (U+201C); nested quotes use the same pair.
- **Q3-Q4.** `"…"`, `“…”`, `«…»` are fixed; `'…'` stays. Quotes around text with no Georgian letters stay unchanged;
  mixed text gets Georgian quotes. / არაქართული შიგთავსი უცვლელი, შერეულს ქართული ბრჭყალი.
- **Q5, Q10.** Not a grammar or spelling tool. Only Georgian-specific rules; nothing about spacing or punctuation
  that is the same as in English. / ეს არ არის გრამატიკის ინსტრუმენტი, მხოლოდ ქართულთან დაკავშირებული წესები.
- **Q6-Q8.** Em dash `—` → hyphen `-` (project rule). ⚠️ En dash `–` → hyphen too, provisional (option `.enDash`).
  Spacing is never changed. / em dash → დეფისი; en dash - წინასწარი; ჰარებს არ ვცვლით.
- **Q9.** Word count as in English: whitespace separates words, a hyphen does not, a number in digits is one word.

## Implemented API / დაწერილი API

```swift
extension StringProtocol {
    func kartuliQuoted() -> String
    var kartuliTypographyIssues: [TypographyIssue]
    func kartuliTypographyFixed(_ options: TypographyOptions = .default) -> String
    var kartuliWordCount: Int
}
public struct TypographyIssue { kind (.nonGeorgianQuotes, .unbalancedQuote, .emDash, .enDash), offset, found, suggestion }
public struct TypographyOptions: OptionSet { .quotes, .emDash, .enDash; .default = all }
```

Dashes are fixed only in strings that contain Georgian. Issue offsets count `Character`s.
ტირე სწორდება მხოლოდ სტრიქონებში, სადაც ქართული ტექსტია.
