// Month and weekday names in the forms an app needs.
// თვეებისა და კვირის დღეების სახელები იმ ფორმებში, რაც აპს სჭირდება.

/// A month of the Gregorian calendar.
///
/// გრიგორიანული კალენდრის თვე.
///
/// ```swift
/// KartuliMonth.november.name()           // "ნოემბერი"
/// KartuliMonth.november.name(.genitive)  // "ნოემბრის"   (30 ნოემბრის შეხვედრა)
/// KartuliMonth.november.name(.inside)    // "ნოემბერში"
/// ```
public enum KartuliMonth: Int, Sendable, Hashable, CaseIterable {
    /// იანვარი
    case january = 1
    /// თებერვალი
    case february
    /// მარტი
    case march
    /// აპრილი
    case april
    /// მაისი
    case may
    /// ივნისი
    case june
    /// ივლისი
    case july
    /// აგვისტო
    case august
    /// სექტემბერი
    case september
    /// ოქტომბერი
    case october
    /// ნოემბერი
    case november
    /// დეკემბერი
    case december

    /// A form of a month name. / თვის სახელის ფორმა.
    public enum Form: Sendable, Hashable, CaseIterable {
        /// ნოემბერი
        case nominative
        /// -ის: ნოემბრის (30 ნოემბრის შეხვედრა)
        case genitive
        /// -ს: ნოემბერს
        case dative
        /// -ში: ნოემბერში
        case inside
        /// -მდე: ნოემბრამდე
        case until
        /// -დან: ნოემბრიდან
        case from
    }

    /// The name in `form`. Forms confirmed by a native speaker.
    /// სახელი `form` ფორმაში. ფორმები დადასტურებულია.
    ///
    /// - Parameter form: The form. Default ``Form/nominative``. / ფორმა. ნაგულისხმევად ``Form/nominative``.
    /// - Returns: The month name. / თვის სახელი.
    public func name(_ form: Form = .nominative) -> String {
        let forms = Self.table[rawValue - 1]
        switch form {
        case .nominative: return forms.0
        case .genitive: return forms.1
        case .dative: return forms.2
        case .inside: return forms.3
        case .until: return forms.4
        case .from: return forms.5
        }
    }

    // Table: SharedRules.generated.swift, from `rules/data/dates/months.json`.
    // ცხრილი: SharedRules.generated.swift, `rules/data/dates/months.json`-იდან.
}

/// A day of the week. Raw values follow `Calendar`: Sunday is 1.
///
/// კვირის დღე. რიცხვები `Calendar`-ის მიხედვითაა: კვირა არის 1.
///
/// ```swift
/// KartuliWeekday.monday.name()             // "ორშაბათი"
/// KartuliWeekday.monday.name(.dative)      // "ორშაბათს"
/// KartuliWeekday.monday.name(.recurring)   // "ორშაბათობით"  (ორშაბათობით დახურულია)
/// ```
public enum KartuliWeekday: Int, Sendable, Hashable, CaseIterable {
    /// კვირა
    case sunday = 1
    /// ორშაბათი
    case monday
    /// სამშაბათი
    case tuesday
    /// ოთხშაბათი
    case wednesday
    /// ხუთშაბათი
    case thursday
    /// პარასკევი
    case friday
    /// შაბათი
    case saturday

    /// A form of a weekday name. There is no -ში form for weekdays.
    /// კვირის დღის ფორმა. -ში ფორმა კვირის დღეებს არ აქვს.
    public enum Form: Sendable, Hashable, CaseIterable {
        /// ორშაბათი
        case nominative
        /// -ის: ორშაბათის
        case genitive
        /// -ს: ორშაბათს
        case dative
        /// -ობით: ორშაბათობით (every Monday / ყოველ ორშაბათს)
        case recurring
        /// -მდე: ორშაბათამდე
        case until
        /// -დან: ორშაბათიდან
        case from
    }

    /// The name in `form`. / სახელი `form` ფორმაში.
    ///
    /// - Parameter form: The form. Default ``Form/nominative``. / ფორმა. ნაგულისხმევად ``Form/nominative``.
    /// - Returns: The weekday name. / კვირის დღის სახელი.
    public func name(_ form: Form = .nominative) -> String {
        let forms = Self.table[rawValue - 1]
        switch form {
        case .nominative: return forms.0
        case .genitive: return forms.1
        case .dative: return forms.2
        case .recurring: return forms.3
        case .until: return forms.4
        case .from: return forms.5
        }
    }

    // Table: SharedRules.generated.swift, from `rules/data/dates/weekdays.json`.
    // ცხრილი: SharedRules.generated.swift, `rules/data/dates/weekdays.json`-იდან.
}
