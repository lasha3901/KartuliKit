// SwiftUI helpers for Georgian-aware text case.
// SwiftUI დამხმარეები ქართულის გათვალისწინებით რეგისტრისთვის.
//
// SwiftUI's `.textCase(.uppercase)` (also applied by default to some List section headers)
// turns Georgian into Mtavruli. `KartuliText` reads the same environment value and applies
// `kartuliUppercased(georgian:)`, so `.kartuliUppercasing(.preserve)` can keep Mkhedruli.
//
// SwiftUI-ის `.textCase(.uppercase)` (ზოგ List-ის სექციის სათაურზე ნაგულისხმევად ჩართულია)
// ქართულს მთავრულად აქცევს. `KartuliText` იმავე environment-ს კითხულობს და
// `kartuliUppercased(georgian:)`-ს იყენებს, ამიტომ `.kartuliUppercasing(.preserve)` მხედრულს დატოვებს.

#if canImport(SwiftUI)
import SwiftUI

private struct KartuliUppercasingKey: EnvironmentKey {
    static let defaultValue: KartuliUppercasing = .mtavruli
}

extension EnvironmentValues {
    /// How ``KartuliText`` uppercases Georgian when the environment text case is `.uppercase`.
    /// როგორ აქცევს ``KartuliText`` ქართულს uppercase-ში, როცა environment-ის textCase `.uppercase`-ია.
    public var kartuliUppercasing: KartuliUppercasing {
        get { self[KartuliUppercasingKey.self] }
        set { self[KartuliUppercasingKey.self] = newValue }
    }
}

extension View {
    /// Sets how ``KartuliText`` views inside this view uppercase Georgian letters.
    ///
    /// ადგენს, როგორ აქცევს ამ view-ში არსებული ``KartuliText`` ქართულ ასოებს uppercase-ში.
    ///
    /// ```swift
    /// Section {
    ///     ...
    /// } header: {
    ///     KartuliText("პარამეტრები Settings")  // "პარამეტრები SETTINGS"
    /// }
    /// .kartuliUppercasing(.preserve)
    /// ```
    ///
    /// - Parameter mode: What uppercasing does with Mkhedruli. / რას უკეთებს uppercase მხედრულს.
    /// - Returns: A view with the mode in its environment. / view, რომლის environment-შიც ეს რეჟიმია.
    public func kartuliUppercasing(_ mode: KartuliUppercasing) -> some View {
        environment(\.kartuliUppercasing, mode)
    }
}

/// A `Text` replacement whose `.textCase` handling of Georgian you control with
/// `kartuliUppercasing(_:)`. By default it uppercases Georgian to Mtavruli, like `Text`.
///
/// `Text`-ის შემცვლელი, სადაც `.textCase`-ის დროს ქართულის ქცევას `kartuliUppercasing(_:)`-ით
/// აკონტროლებ. ნაგულისხმევად ქართულს მთავრულად აქცევს, როგორც `Text`.
///
/// ```swift
/// KartuliText("შენახვა Save")
///     .textCase(.uppercase)              // "ᲨᲔᲜᲐᲮᲕᲐ SAVE"
///     .kartuliUppercasing(.preserve)    // "შენახვა SAVE"
/// ```
public struct KartuliText: View {
    private let content: String
    @Environment(\.textCase) private var textCase
    @Environment(\.kartuliUppercasing) private var kartuliUppercasing

    /// Creates a view that displays a string without localizing it.
    /// ქმნის view-ს, რომელიც სტრიქონს ლოკალიზაციის გარეშე აჩვენებს.
    ///
    /// - Parameter content: The text to show. / საჩვენებელი ტექსტი.
    public init(verbatim content: String) {
        self.content = content
    }

    /// Creates a view that displays a string without localizing it.
    /// ქმნის view-ს, რომელიც სტრიქონს ლოკალიზაციის გარეშე აჩვენებს.
    ///
    /// - Parameter content: The text to show. / საჩვენებელი ტექსტი.
    public init<S: StringProtocol>(_ content: S) {
        self.content = String(content)
    }

    /// Creates a view that displays localized text from a key in the main bundle.
    /// ქმნის view-ს, რომელიც მთავარი bundle-დან ლოკალიზებულ ტექსტს აჩვენებს.
    ///
    /// - Parameter key: The localization key. / ლოკალიზაციის გასაღები.
    public init(localized key: String.LocalizationValue) {
        self.content = String(localized: key)
    }

    /// The text, cased by the environment. / ტექსტი environment-ის რეგისტრით.
    public var body: some View {
        Text(verbatim: cased)
            .textCase(nil)
    }

    private var cased: String {
        switch textCase {
        case .uppercase?: content.kartuliUppercased(georgian: kartuliUppercasing)
        case .lowercase?: content.lowercased()
        default: content
        }
    }
}
#endif
