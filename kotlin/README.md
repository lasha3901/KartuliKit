# KartuliKit for Kotlin (JVM and Android)

**Georgian language support for Android and the JVM.** The Kotlin port of the
[KartuliKit](https://github.com/lasha3901/KartuliKit) Swift package: same rules, same names, same tests.

**ქართული ენის მხარდაჭერა Android-ისა და JVM-ისთვის.** [ქართული სექცია ↓](#ქართულად)

> [!WARNING]
> **Not on Maven Central yet.** All language modules are ported; the library will be published after a review.
>
> **Maven Central-ზე ჯერ არ არის.** ენის ყველა მოდული გადმოტანილია; ბიბლიოთეკა გამოქვეყნდება შემოწმების შემდეგ.

- Kotlin/JVM library, Java 8 bytecode: works on Android (minSdk 21) and any JVM
- **Zero runtime dependencies** (only the Kotlin standard library)
- One artifact `com.lashasoft:kartulikit`, one package per module: `com.lashasoft.kartulikit.core`, `.casing` ...
- Every language rule passes the shared test cases in [`rules/tests`](../rules/tests), like the Swift package
- Apache-2.0

## Installation

After the first release (Gradle, Kotlin DSL):

```kotlin
dependencies {
    implementation("com.lashasoft:kartulikit:0.1.0")
}
```

Needs Kotlin 1.9 or newer; Java 8 bytecode, so Android minSdk 21 works (dates need `java.time`, see below).

## Usage

```kotlin
import com.lashasoft.kartulikit.core.*
import com.lashasoft.kartulikit.casing.*
import com.lashasoft.kartulikit.translit.*
import com.lashasoft.kartulikit.numbers.*
import com.lashasoft.kartulikit.format.*
import com.lashasoft.kartulikit.dates.*
import com.lashasoft.kartulikit.typography.*
import com.lashasoft.kartulikit.grammar.*
import com.lashasoft.kartulikit.search.*

"ᲗᲑᲘᲚᲘᲡᲘ".kartuliConverted(to = KartuliScript.MKHEDRULI)       // "თბილისი"
"ᲗᲑᲘᲚᲘ​ᲡᲘ".kartuliNormalized()                             // "თბილისი"
"iPhone-ის ეკრანი".containsGeorgian                             // true
"თბილისი და ქუთaისი".kartuliMixedScriptWords                    // ["ქუთaისი"]
"Save შენახვა".kartuliUppercased()                              // "SAVE ᲨᲔᲜᲐᲮᲕᲐ"
"iPhone-ის ეკრანი".kartuliUppercased(georgian = KartuliUppercasing.PRESERVE) // "IPHONE-ის ეკრანი"
"წყალტუბო".kartuliRomanized()                                   // "tsqaltubo"
"წყალტუბო".kartuliRomanized(KartuliRomanization.NATIONAL_WITH_APOSTROPHES) // "ts'q'alt'ubo"
"ᲗᲑᲘᲚᲘᲡᲘ".kartuliRomanized()                                    // "TBILISI"
"saqarTvelo".kartuliKeyboardLayoutFixed(KartuliLayoutConversion.LATIN_TO_GEORGIAN) // "საქართველო"
1985.kartuliWords                                               // "ათას ცხრაას ოთხმოცდახუთი"
21.kartuliOrdinalWords                                          // "ოცდამეერთე"
21.kartuliOrdinalShort                                          // "21-ე"
2026.kartuliAlphabeticNumeral()                                 // "ცკვ"
KartuliMoney(5, 30, KartuliMoney.Currency.LARI).words()         // "ხუთი ლარი და ოცდაათი თეთრი"
KartuliMoney(1234, 50, KartuliMoney.Currency.LARI).formatted()  // "1 234.50 ₾" (no-break spaces)
KartuliPhoneNumber.parse("555-12-34-56")?.formatted()           // "+995 555 12 34 56"
Instant.now().kartuliFormatted(timeZone = ZoneId.of("Asia/Tbilisi")) // "2026 წლის 1 დეკემბერი"
fiveMinutesAgo.kartuliRelative()                                // "5 წუთის წინ"
kartuliDuration(3930)                                           // "1 საათი, 5 წუთი და 30 წამი"
KartuliMonth.NOVEMBER.name(KartuliMonth.Form.INSIDE)            // "ნოემბერში"
"ფილმი \"მამა\"".kartuliTypographyFixed()                       // "ფილმი „მამა“"
"iPhone-ის ეკრანი 6.1 დიუმია".kartuliWordCount                   // 4
KartuliNoun("ფაილი", adjectives = listOf("დიდი")).form(KartuliNounForm.INSIDE) // "დიდ ფაილში"
KartuliNoun("ნოემბერი").form(KartuliNounForm.GENITIVE)          // "ნოემბრის"
5.kartuliCounted(KartuliNoun("ფაილი"), KartuliNounForm.INSIDE, KartuliNumberStyle.WORDS) // "ხუთ ფაილში"
"თბილისი".kartuliMatches("tbilisshi")                           // true
listOf("ბათუმი", "თბილისი").kartuliSearch("Tbilisi")             // ["თბილისი"]
cities.kartuliSearch("tbilisi") { it.name }                     // any type, by its text
KartuliSearch().key("ᲗᲑᲘᲚᲘᲡᲘ, ქუთაისი")                         // "tbilisi kutaisi" (for a database index)
```

Names follow the Swift 1.0 API: Swift members on `String` or `Int` are Kotlin extensions with the same name
(`"თბილისი".kartuliRomanized()`), Swift argument labels are named parameters, and Swift enum cases are
Kotlin enum constants in upper case (`.mkhedruli` → `KartuliScript.MKHEDRULI`).

Dates are `java.time.Instant` with a `ZoneId` (Swift: `Date` with `TimeZone`). On Android `java.time` needs API 26,
or [core library desugaring](https://developer.android.com/studio/write/java8-support#library-desugaring) on older versions.

Mkhedruli → Mtavruli in `kartuliUppercased()` is done by KartuliKit itself, so it works on every Android version.
The built-in `lowercase()` turns Mtavruli into Mkhedruli on Android 9+ (Unicode 11); on older versions use
`kartuliNormalized()`.

## Optional: chat-style Latin → Georgian / ჩატის ლათინური → ქართული

A separate artifact `com.lashasoft:kartulikit-dictionary` (not published yet) bundles a ~6 MB list of about
200 000 word forms with frequencies (credits in `META-INF/NOTICE`):

ცალკე artifact `com.lashasoft:kartulikit-dictionary` (ჯერ გამოუქვეყნებელი), დაახლოებით 200 000 ფორმის სიით:

```kotlin
import com.lashasoft.kartulikit.dictionary.*

"gamarjoba, rogor xar?".kartuliFromInformalLatin()  // "გამარჯობა, როგორ ხარ?"
"kudi".kartuliInformalCandidates()                  // ["ქუდი", "კუდი"]
KartuliWordList.shared.frequency("ქუდი")            // 4561
```

## Development

```sh
cd kotlin
./gradlew check            # generated tables up to date + tests
./gradlew generateRules    # after changing ../rules/data/*.json
```

Rule tables in `src/main/kotlin/<module>/SharedRules.generated.kt` are generated from [`rules/data`](../rules/data):
change the JSON, never the generated file. Tests read [`rules/tests`](../rules/tests) and fail if a case file of
a ported module is not used.

## Publishing / გამოქვეყნება

Maintainers: set `version` in `build.gradle.kts`, then run the **Publish Kotlin** workflow in GitHub Actions
(`.github/workflows/kotlin-publish.yml`; needs the Maven Central token and the GPG key as repository secrets).
`./gradlew publishToMavenLocal` builds the same artifacts locally without keys.

## ქართულად

KartuliKit-ის Kotlin ვერსია Android-ისა და JVM-ისთვის: იგივე წესები, იგივე სახელები და იგივე ტესტები, რაც Swift
პაკეტში. runtime-ზე დამოკიდებულება არ აქვს (მხოლოდ Kotlin-ის სტანდარტული ბიბლიოთეკა), მუშაობს Android-ზე
(minSdk 21) და ნებისმიერ JVM-ზე.

- სახელები Swift 1.0-ისაა: `"თბილისი".kartuliRomanized()`, `21.kartuliWords()`.
- წესების ცხრილები `rules/data/*.json`-იდან გენერირდება (`./gradlew generateRules`); გენერირებულ ფაილს ხელით ნუ შეცვლი.
- ტესტები `rules/tests/*.json`-ს კითხულობს: `./gradlew check`.
- თარიღები `java.time.Instant`-ია; Android-ზე API 26+ ან ძველ ვერსიებზე desugaring.
- Maven Central-ზე (`com.lashasoft:kartulikit`) GitHub Actions-ის „Publish Kotlin“ workflow აქვეყნებს.
