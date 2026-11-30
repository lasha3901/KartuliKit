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
    case january = 1, february, march, april, may, june, july, august, september, october, november, december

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

    // nominative, -ის, -ს, -ში, -მდე, -დან
    // Shared source: `rules/data/dates/months.json`; a test compares them.
    // საერთო წყარო: `rules/data/dates/months.json`; ტესტი ადარებს.
    static let table: [(String, String, String, String, String, String)] = [
        ("იანვარი", "იანვრის", "იანვარს", "იანვარში", "იანვრამდე", "იანვრიდან"),
        ("თებერვალი", "თებერვლის", "თებერვალს", "თებერვალში", "თებერვლამდე", "თებერვლიდან"),
        ("მარტი", "მარტის", "მარტს", "მარტში", "მარტამდე", "მარტიდან"),
        ("აპრილი", "აპრილის", "აპრილს", "აპრილში", "აპრილამდე", "აპრილიდან"),
        ("მაისი", "მაისის", "მაისს", "მაისში", "მაისამდე", "მაისიდან"),
        ("ივნისი", "ივნისის", "ივნისს", "ივნისში", "ივნისამდე", "ივნისიდან"),
        ("ივლისი", "ივლისის", "ივლისს", "ივლისში", "ივლისამდე", "ივლისიდან"),
        ("აგვისტო", "აგვისტოს", "აგვისტოს", "აგვისტოში", "აგვისტომდე", "აგვისტოდან"),
        ("სექტემბერი", "სექტემბრის", "სექტემბერს", "სექტემბერში", "სექტემბრამდე", "სექტემბრიდან"),
        ("ოქტომბერი", "ოქტომბრის", "ოქტომბერს", "ოქტომბერში", "ოქტომბრამდე", "ოქტომბრიდან"),
        ("ნოემბერი", "ნოემბრის", "ნოემბერს", "ნოემბერში", "ნოემბრამდე", "ნოემბრიდან"),
        ("დეკემბერი", "დეკემბრის", "დეკემბერს", "დეკემბერში", "დეკემბრამდე", "დეკემბრიდან"),
    ]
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
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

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

    // nominative, -ის, -ს, -ობით, -მდე, -დან
    // Shared source: `rules/data/dates/weekdays.json`; a test compares them.
    // საერთო წყარო: `rules/data/dates/weekdays.json`; ტესტი ადარებს.
    static let table: [(String, String, String, String, String, String)] = [
        ("კვირა", "კვირის", "კვირას", "კვირაობით", "კვირამდე", "კვირიდან"),
        ("ორშაბათი", "ორშაბათის", "ორშაბათს", "ორშაბათობით", "ორშაბათამდე", "ორშაბათიდან"),
        ("სამშაბათი", "სამშაბათის", "სამშაბათს", "სამშაბათობით", "სამშაბათამდე", "სამშაბათიდან"),
        ("ოთხშაბათი", "ოთხშაბათის", "ოთხშაბათს", "ოთხშაბათობით", "ოთხშაბათამდე", "ოთხშაბათიდან"),
        ("ხუთშაბათი", "ხუთშაბათის", "ხუთშაბათს", "ხუთშაბათობით", "ხუთშაბათამდე", "ხუთშაბათიდან"),
        ("პარასკევი", "პარასკევის", "პარასკევს", "პარასკევობით", "პარასკევამდე", "პარასკევიდან"),
        ("შაბათი", "შაბათის", "შაბათს", "შაბათობით", "შაბათამდე", "შაბათიდან"),
    ]
}
