// Tests for months, weekdays, dates, relative time and durations.
// ტესტები: თვეები, კვირის დღეები, თარიღი, ფარდობითი დრო, ხანგრძლივობა.
//
// Rules confirmed by Lasha (2026-11-30): D1-D6. Examples live in `rules/tests/dates/*.json`,
// tables in `rules/data/dates/*.json`, shared with the other language ports.
// ლაშას მიერ დადასტურებული წესები (D1-D6). მაგალითები `rules/tests/dates/*.json`-შია,
// ცხრილები `rules/data/dates/*.json`-ში, საერთო სხვა ენების ვერსიებთან.

import Foundation
import Testing
import KartuliTestSupport
@testable import KartuliDates
import KartuliNumbers

/// A local time "yyyy-MM-dd HH:mm[:ss]" in `timeZone`. / ადგილობრივი დრო `timeZone`-ში.
func date(_ text: String, _ timeZone: TimeZone) -> Date {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = timeZone
    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return formatter.date(from: text.count == 16 ? text + ":00" : text)!
}

/// The date and time zone of a shared case input. / საერთო მაგალითის თარიღი და დროის სარტყელი.
func dateInput(_ example: SharedCase, _ key: String = "date") throws -> (Date, TimeZone) {
    let identifier = try #require(example.input["timeZone"]?.string)
    let zone = try #require(TimeZone(identifier: identifier))
    let text = try #require(example.input[key]?.string)
    return (date(text, zone), zone)
}

let monthIDs = ["january", "february", "march", "april", "may", "june", "july", "august", "september",
                "october", "november", "december"]
let weekdayIDs = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]

@Suite("Months and weekdays / თვეები და კვირის დღეები")
struct NameTests {
    @Test("Month forms / თვის ფორმები", arguments: SharedRules.cases("dates/month-name"))
    func month(_ example: SharedCase) throws {
        let id = try #require(example.input.string)
        let index = try #require(monthIDs.firstIndex(of: id))
        let month = try #require(KartuliMonth(rawValue: index + 1))
        let form: KartuliMonth.Form = switch example.options["form"]?.string {
        case "genitive": .genitive
        case "dative": .dative
        case "inside": .inside
        case "until": .until
        case "from": .from
        default: .nominative
        }
        #expect(month.name(form) == example.expected.string)
    }

    @Test("Weekday forms / კვირის დღის ფორმები", arguments: SharedRules.cases("dates/weekday-name"))
    func weekday(_ example: SharedCase) throws {
        let id = try #require(example.input.string)
        let index = try #require(weekdayIDs.firstIndex(of: id))
        let weekday = try #require(KartuliWeekday(rawValue: index + 1))
        let form: KartuliWeekday.Form = switch example.options["form"]?.string {
        case "genitive": .genitive
        case "dative": .dative
        case "recurring": .recurring
        case "until": .until
        case "from": .from
        default: .nominative
        }
        #expect(weekday.name(form) == example.expected.string)
    }

    @Test("Swift tables = shared JSON tables / Swift-ის ცხრილები = საერთო JSON ცხრილები")
    func tablesMatchSharedData() throws {
        let months = try #require(SharedRules.json("data/dates/months")["months"]?.array)
        #expect(months.compactMap { $0["id"]?.string } == monthIDs)
        #expect(months.map { row in ["nominative", "genitive", "dative", "inside", "until", "from"].map { row[$0]?.string ?? "" } }
            == KartuliMonth.table.map { [$0.0, $0.1, $0.2, $0.3, $0.4, $0.5] })
        let weekdays = try #require(SharedRules.json("data/dates/weekdays")["weekdays"]?.array)
        #expect(weekdays.compactMap { $0["id"]?.string } == weekdayIDs)
        #expect(weekdays.map { row in ["nominative", "genitive", "dative", "recurring", "until", "from"].map { row[$0]?.string ?? "" } }
            == KartuliWeekday.table.map { [$0.0, $0.1, $0.2, $0.3, $0.4, $0.5] })
    }

    @Test("From a date / თარიღიდან")
    func fromDate() throws {
        let tbilisi = try #require(TimeZone(identifier: "Asia/Tbilisi"))
        let monday = date("2026-11-30 14:30", tbilisi)
        #expect(monday.kartuliWeekday(timeZone: tbilisi) == .monday)
        #expect(monday.kartuliMonth(timeZone: tbilisi) == .november)
    }
}

@Suite("Dates and times / თარიღი და დრო")
struct FormattingTests {
    @Test("Date / თარიღი", arguments: SharedRules.cases("dates/format-date"))
    func longDate(_ example: SharedCase) throws {
        let (day, zone) = try dateInput(example)
        let style: KartuliDateStyle = example.options["style"]?.string == "dayMonthYear" ? .dayMonthYear : .long
        let includesTime = example.options["includesTime"]?.bool ?? false
        #expect(day.kartuliFormatted(style, includesTime: includesTime, timeZone: zone) == example.expected.string)
    }

    @Test("Time / დრო", arguments: SharedRules.cases("dates/format-time"))
    func time(_ example: SharedCase) throws {
        let (day, zone) = try dateInput(example)
        #expect(day.kartuliTime(timeZone: zone) == example.expected.string)
    }
}

@Suite("Relative time / ფარდობითი დრო")
struct RelativeTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("dates/relative-time"))
    func shared(_ example: SharedCase) throws {
        let (day, zone) = try dateInput(example)
        let (reference, _) = try dateInput(example, "reference")
        let numbers: KartuliNumberStyle = example.options["numbers"]?.string == "words" ? .words : .digits
        #expect(day.kartuliRelative(to: reference, numbers: numbers, timeZone: zone) == example.expected.string)
    }

    @Test("Swift words = shared JSON / Swift-ის სიტყვები = საერთო JSON")
    func wordsMatchSharedData() {
        let data = SharedRules.json("data/dates/relative-time")
        func pair(_ value: JSONValue?) -> [String?] { [value?["past"]?.string, value?["future"]?.string] }
        func swift(_ pair: RelativeWords.Pair) -> [String?] { [pair.past, pair.future] }
        #expect(data["ago"]?.string == RelativeWords.ago)
        #expect(pair(data["underAMinute"]) == swift(RelativeWords.underAMinute))
        #expect(pair(data["oneDay"]) == swift(RelativeWords.oneDay))
        #expect(pair(data["twoDays"]) == swift(RelativeWords.twoDays))
        let units: [(String, RelativeWords.Pair)] = [
            ("minute", RelativeWords.minute), ("hour", RelativeWords.hour), ("day", RelativeWords.day),
            ("week", RelativeWords.week), ("month", RelativeWords.month), ("year", RelativeWords.year),
        ]
        #expect(data["units"]?.object?.count == units.count)
        for (name, words) in units {
            #expect(pair(data["units"]?[name]) == swift(words), "\(name)")
        }
    }
}

@Suite("Durations / ხანგრძლივობა")
struct DurationTests {
    @Test("Shared cases / საერთო მაგალითები", arguments: SharedRules.cases("dates/duration"))
    func shared(_ example: SharedCase) throws {
        guard case .number(let seconds) = example.input else { Issue.record("input is not a number"); return }
        let style: KartuliDurationStyle = example.options["style"]?.string == "short" ? .short : .full
        #expect(kartuliDuration(seconds: seconds, style: style) == example.expected.string)
    }

    @Test("Swift units = shared JSON / Swift-ის ერთეულები = საერთო JSON")
    func unitsMatchSharedData() throws {
        let data = SharedRules.json("data/dates/duration")
        let units = try #require(data["units"]?.array)
        #expect(units.compactMap { $0["seconds"]?.int } == DurationUnits.all.map(\.seconds))
        #expect(units.compactMap { $0["full"]?.string } == DurationUnits.all.map(\.full))
        #expect(units.compactMap { $0["short"]?.string } == DurationUnits.all.map(\.short))
        #expect(data["joiner"]?.string == DurationUnits.joiner)
    }
}
