# KartuliTypography v0.2 - API design / API დიზაინი

Status: **draft for review** / სტატუსი: **განსახილველი დრაფტი**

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

## Questions / კითხვები ❓

### Quotes / ბრჭყალები

- **Q1.** ბრჭყალები: გამხსნელი „ (U+201E, ქვედა) და დამხურავი “ (U+201C, ზედა). სწორია?
- **Q2.** ბრჭყალი ბრჭყალში (ჩადგმული ციტატა): რომელი? მაგალითად „... ‚...‘ ...“, «...» თუ სხვა?
- **Q3.** რომელი უნდა გასწორდეს ქართულ ტექსტში: `"..."`, `“...”`, `«...»`? და ერთმაგი `'...'`? (აპოსტროფს
  სიტყვის შიგნით, მაგალითად `ts'q'alt'ubo`-ში, არ შევეხებით.)
- **Q4.** შერეულ ტექსტში (მაგალითად „Save“ ღილაკი, ან ინგლისური ციტატა ქართულ წინადადებაში) ქართული ბრჭყალები
  ყველგან, თუ მხოლოდ მაშინ, როცა ბრჭყალებს შიგნით ქართული ტექსტია?
- **Q5.** პუნქტუაცია დამხურავ ბრჭყალთან: „თბილისი“. თუ „თბილისი.“? ამაზე შემოწმება გინდა?

### Hyphen and dash / დეფისი და ტირე

- **Q6.** em dash (—) → დეფისი ჰარებით (` - `). en dash (–)-იც იგივე წესით?
- **Q7.** რიცხვების დიაპაზონი: `2020–2026` → `2020-2026` (ჰარების გარეშე)? `10–15 ლარი` → `10-15 ლარი`?
- **Q8.** დეფისი, როგორც ტირე, ყოველთვის ჰარებით (`სიტყვა - სიტყვა`)? გავასწოროთ `სიტყვა -სიტყვა` და `სიტყვა- სიტყვა`?
  რთულ სიტყვებში (`ქართულ-ინგლისური`, `iPhone-ის`, `მე-5`) ჰარები არ არის - სწორია?

### Word count / სიტყვების თვლა

- **Q9.** რა არის ერთი სიტყვა? `iPhone-ის` (1?), `ქართულ-ინგლისური` (1?), `მე-5` (1?), `2026` (ვთვლით?), `6.1` (1?),
  `₾` (არა?). მე ვგეგმავ: სიტყვაა ასოების ან ციფრების მწკრივი, დეფისით ან აპოსტროფით გაერთიანებული; ცალკე
  სიმბოლოები (₾, %, -) არ ითვლება.

### Scope / მოცულობა

- **Q10.** სხვა რამე, რაც v0.2-ში გინდა? მაგალითად `...` → `…`, ზედმეტი ჰარი პუნქტუაციის წინ (`სიტყვა ,`),
  ორმაგი ჰარი, non-breaking space რიცხვსა და ერთეულს შორის (`5 ₾`)?
