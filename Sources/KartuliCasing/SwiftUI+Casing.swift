// SwiftUI helpers for Georgian-aware text case.
// SwiftUI დამხმარეები ქართულის გათვალისწინებით რეგისტრისთვის.
//
// SwiftUI's `.textCase(.uppercase)` (also applied by default to some List section headers)
// turns Georgian into Mtavruli. `KartuliText` reads the same environment value and applies
// `kartuliUppercased(georgian:)` instead.
//
// SwiftUI-ის `.textCase(.uppercase)` (ზოგ List-ის სექციის სათაურზე ნაგულისხმევად ჩართულია)
// ქართულს მთავრულად აქცევს. `KartuliText` იმავე environment-ს კითხულობს და მის ნაცვლად
// `kartuliUppercased(georgian:)`-ს იყენებს.

#if canImport(SwiftUI)
import SwiftUI

private struct GeorgianUppercasingKey: EnvironmentKey {
    static let defaultValue: GeorgianUppercasing = .preserve
}

extension EnvironmentValues {
    /// How ``KartuliText`` uppercases Georgian when the environment text case is `.uppercase`.
    /// როგორ აქცევს ``KartuliText`` ქართულს uppercase-ში, როცა environment-ის textCase `.uppercase`-ია.
    public var georgianUppercasing: GeorgianUppercasing {
        get { self[GeorgianUppercasingKey.self] }
        set { self[GeorgianUppercasingKey.self] = newValue }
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
    /// .georgianUppercasing(.preserve)
    /// ```
    public func georgianUppercasing(_ mode: GeorgianUppercasing) -> some View {
        environment(\.georgianUppercasing, mode)
    }
}

/// A `Text` replacement that respects `.textCase` without turning Georgian into Mtavruli.
///
/// `Text`-ის შემცვლელი, რომელიც `.textCase`-ს იცავს, ოღონდ ქართულს მთავრულად არ აქცევს.
///
/// ```swift
/// KartuliText("შენახვა Save")
///     .textCase(.uppercase)  // shows "შენახვა SAVE" / აჩვენებს "შენახვა SAVE"
/// ```
public struct KartuliText: View {
    private let content: String
    @Environment(\.textCase) private var textCase
    @Environment(\.georgianUppercasing) private var georgianUppercasing

    /// Creates a view that displays a string without localizing it.
    /// ქმნის view-ს, რომელიც სტრიქონს ლოკალიზაციის გარეშე აჩვენებს.
    public init(verbatim content: String) {
        self.content = content
    }

    /// Creates a view that displays a string without localizing it.
    /// ქმნის view-ს, რომელიც სტრიქონს ლოკალიზაციის გარეშე აჩვენებს.
    public init<S: StringProtocol>(_ content: S) {
        self.content = String(content)
    }

    /// Creates a view that displays localized text from a key in the main bundle.
    /// ქმნის view-ს, რომელიც მთავარი bundle-დან ლოკალიზებულ ტექსტს აჩვენებს.
    public init(localized key: String.LocalizationValue) {
        self.content = String(localized: key)
    }

    public var body: some View {
        Text(verbatim: cased)
            .textCase(nil)
    }

    private var cased: String {
        switch textCase {
        case .uppercase?: content.kartuliUppercased(georgian: georgianUppercasing)
        case .lowercase?: content.kartuliLowercased()
        default: content
        }
    }
}
#endif
