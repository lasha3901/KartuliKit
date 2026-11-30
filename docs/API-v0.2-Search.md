# KartuliSearch v0.2 - API design / API დიზაინი

Status: **draft for review** / სტატუსი: **განსახილველი დრაფტი**

Goal: find Georgian text however the user types the query: Georgian, Mtavruli, official Latin (`tbilisi`),
chat Latin on the Georgian keyboard layout (`saqartvelo`, `wyali`), with small typos.
მიზანი: ქართული ტექსტის პოვნა, როგორც არ უნდა აკრიფოს მომხმარებელმა: ქართულად, მთავრულით, ოფიციალური
ლათინურით (`tbilisi`), ქართული განლაგების ლათინურით (`saqartvelo`, `wyali`), მცირე შეცდომებით.

## 1. How it works / როგორ მუშაობს

Everything is compared as a **search key**: a lowercase Latin skeleton built only from what v0.1 already has
(normalization, keyboard layout, National romanization without apostrophes). No new language rule.
ყველაფერი **საძიებო გასაღებით** დარდება: lowercase ლათინური ჩონჩხი, აგებული მხოლოდ v0.1-ის წესებით.

- Text / ტექსტი: `kartuliNormalized()` → `romanized(.national)` → lowercased. `თბილისი`, `ᲗᲑᲘᲚᲘᲡᲘ` → `tbilisi`.
- Query / მოთხოვნა: up to three keys, a match on any of them counts:
  1. the query itself, lowercased, apostrophes removed (`ts'q'alt'ubo` → `tsqaltubo`);
  2. keyboard layout → Georgian → key (`saqartvelo` → საქართველო → `sakartvelo`, `wyali` → წყალი → `tsqali`);
  3. the same with the query lowercased first (`Zugdidi` would otherwise be ძუგდიდი).

Checked with the v0.1 tables / შემოწმებულია v0.1-ის ცხრილებით:

| query | text | match |
|---|---|---|
| `tbilisi`, `Tbilisi`, `ᲗᲑᲘᲚᲘᲡᲘ` | თბილისი | ✅ |
| `saqartvelo`, `sakartvelo`, `saqarTvelo` | საქართველო | ✅ |
| `tsqaltubo`, `ts'q'alt'ubo`, `wyaltubo` | წყალტუბო | ✅ |
| `chemi`, `Cemi` | ჩემი | ✅ |
| `shota`, `Zugdidi`, `mtskheta`, `kutaisi`, `khachapuri` | შოთა, ზუგდიდი, მცხეთა, ქუთაისი, ხაჭაპური | ✅ |
| `ტბილისი` (wrong letter / არასწორი ასო) | თბილისი | ✅ ❓ S1 |
| `xachapuri`, `gvino`, `djavakheti` | ხაჭაპური, ღვინო, ჯავახეთი | ❌ without fuzzy ❓ S5 |

Side effect: aspirate and ejective pairs become equal in search (თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ), because the
romanization without apostrophes does not tell them apart. ❓ S1
გვერდითი ეფექტი: ძებნაში თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ.

## 2. API

```swift
public struct KartuliSearch: Sendable {
    public struct Options: Sendable {
        public var matchesPrefix: Bool = true          // "tbil" finds თბილისი (search as you type)
        public var typoTolerance: TypoTolerance = .automatic
    }
    public enum TypoTolerance: Sendable { case none, automatic, maximum(Int) }   // ❓ S3

    public init(options: Options = .init())

    /// The search key of a text. / ტექსტის საძიებო გასაღები.
    public func key(for text: some StringProtocol) -> String          // "ᲗᲑᲘᲚᲘᲡᲘ" → "tbilisi"

    /// Every query word must match a word of the text. / მოთხოვნის ყველა სიტყვა ტექსტის რომელიმე სიტყვას უნდა დაემთხვეს.
    public func matches(_ query: some StringProtocol, in text: some StringProtocol) -> Bool

    /// 1.0 exact, lower for prefix and typo matches, nil for no match. / 1.0 ზუსტი, ნაკლები - prefix/შეცდომა, nil - არა.
    public func score(_ query: some StringProtocol, in text: some StringProtocol) -> Double?
}

extension StringProtocol {
    func kartuliMatches(_ query: some StringProtocol) -> Bool
}

extension Sequence {
    /// Matching elements, best first. / შესაბამისი ელემენტები, საუკეთესო პირველი.
    func kartuliSearch(_ query: String, by text: (Element) -> String) -> [Element]
}
```

```swift
let cities = ["თბილისი", "ქუთაისი", "ბათუმი", "წყალტუბო"]
cities.kartuliSearch("tbil", by: { $0 })        // ["თბილისი"]
cities.kartuliSearch("wyaltubo", by: { $0 })    // ["წყალტუბო"]
"საგზაო შემთხვევა".kartuliMatches("sagzao")     // true
```

Performance: keys can be cached by the caller; `key(for:)` is public for that (for example to store in Core Data / SwiftData).
სისწრაფე: გასაღები შეიძლება შეინახო (მაგალითად SwiftData-ში); ამისთვის `key(for:)` საჯაროა.

Fuzzy matching: Damerau-Levenshtein distance on keys (a swap of two letters counts as one typo).

---

## Questions / კითხვები ❓

- **S1.** ძებნაში თ=ტ, ქ=კ, ფ=პ, ჩ=ჭ, ც=წ ერთნაირად ჩაითვალოს? ანუ „ტბილისი“-თ ძებნამ „თბილისი“ იპოვოს?
  ჩემი აზრით ეს ძებნისთვის კარგია (მომხმარებელი ხშირად ცდება), მაგრამ შენი გადაწყვეტილებაა.
- **S2.** prefix-ით ძებნა ნაგულისხმევად ჩართული იყოს (`tbil` → თბილისი)?
- **S3.** რამდენი შეცდომა ვაპატიოთ? ჩემი შემოთავაზება: 1-3 ასოიან სიტყვაში 0, 4-7 ასოიანში 1, 8+ ასოიანში 2.
- **S4.** ბრუნვები: „თბილისში“ ტექსტში „თბილისი“-ს ძებნამ იპოვოს? ეს Grammar-ის (v0.4) საქმეა; v0.2-ში prefix
  ნაწილობრივ ფარავს („თბილის“). საკმარისია ახლა?
- **S5.** არაფორმალური ლათინურის რომელი ჩვევები დავამატოთ, რომ fuzzy-ის გარეშე იპოვოს? მაგალითად:
  `x` = ხ (`xachapuri`), `g` = ღ (`gvino`), `dj`/`dzh` = ჯ (`djavakheti`), `y` = ყ, `j` = ჟ, `c` = ც, `4` = ჩ.
  მხოლოდ ის, რასაც შენ დაადასტურებ.
- **S6.** რუსული კირილიცით ძებნა (`Тбилиси`) v0.2-ში საჭიროა, თუ მოგვიანებით?
