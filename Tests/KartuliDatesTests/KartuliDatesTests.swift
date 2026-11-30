import Foundation
import Testing
@testable import KartuliDates

// Rules confirmed by Lasha (2026-11-30): D1-D6. / ლაშას მიერ დადასტურებული წესები.

let tbilisi = TimeZone(identifier: "Asia/Tbilisi")!

func date(_ text: String) -> Date {
    // "2026-11-30 14:30" in Tbilisi time. / თბილისის დროით.
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = tbilisi
    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return formatter.date(from: text.count == 16 ? text + ":00" : text)!
}

@Suite("Months and weekdays / თვეები და კვირის დღეები")
struct NameTests {
    @Test func monthForms() {
        // D2: the confirmed table. / D2: დადასტურებული ცხრილი.
        let expected: [KartuliMonth: [String]] = [
            .january: ["იანვარი", "იანვრის", "იანვარს", "იანვარში", "იანვრამდე", "იანვრიდან"],
            .february: ["თებერვალი", "თებერვლის", "თებერვალს", "თებერვალში", "თებერვლამდე", "თებერვლიდან"],
            .august: ["აგვისტო", "აგვისტოს", "აგვისტოს", "აგვისტოში", "აგვისტომდე", "აგვისტოდან"],
            .november: ["ნოემბერი", "ნოემბრის", "ნოემბერს", "ნოემბერში", "ნოემბრამდე", "ნოემბრიდან"],
        ]
        for (month, forms) in expected {
            #expect(KartuliMonth.Form.allCases.map { month.name($0) } == forms)
        }
        #expect(KartuliMonth.allCases.map { $0.name() } == [
            "იანვარი", "თებერვალი", "მარტი", "აპრილი", "მაისი", "ივნისი",
            "ივლისი", "აგვისტო", "სექტემბერი", "ოქტომბერი", "ნოემბერი", "დეკემბერი",
        ])
    }

    @Test func weekdayForms() {
        // D3. Sunday is 1, as in Calendar. / კვირა არის 1.
        #expect(KartuliWeekday.Form.allCases.map { KartuliWeekday.monday.name($0) } ==
            ["ორშაბათი", "ორშაბათის", "ორშაბათს", "ორშაბათობით", "ორშაბათამდე", "ორშაბათიდან"])
        #expect(KartuliWeekday.Form.allCases.map { KartuliWeekday.sunday.name($0) } ==
            ["კვირა", "კვირის", "კვირას", "კვირაობით", "კვირამდე", "კვირიდან"])
        #expect(KartuliWeekday.friday.name(.recurring) == "პარასკევობით")
        #expect(KartuliWeekday.allCases.map { $0.name() } ==
            ["კვირა", "ორშაბათი", "სამშაბათი", "ოთხშაბათი", "ხუთშაბათი", "პარასკევი", "შაბათი"])
    }

    @Test func fromDate() {
        let monday = date("2026-11-30 14:30")
        #expect(monday.kartuliWeekday(timeZone: tbilisi) == .monday)
        #expect(monday.kartuliMonth(timeZone: tbilisi) == .november)
    }
}

@Suite("Dates and times / თარიღი და დრო")
struct FormattingTests {
    @Test func longDate() {
        // D1: default „2026 წლის 30 ნოემბერი“, option „30 ნოემბერი, 2026“.
        let day = date("2026-11-30 14:30")
        #expect(day.kartuliFormatted(timeZone: tbilisi) == "2026 წლის 30 ნოემბერი")
        #expect(day.kartuliFormatted(.dayMonthYear, timeZone: tbilisi) == "30 ნოემბერი, 2026")
        #expect(date("1991-04-09 10:00").kartuliFormatted(timeZone: tbilisi) == "1991 წლის 9 აპრილი")
    }

    @Test func time() {
        // D6: 24-hour, two-digit hour. / D6: 24-საათიანი, ორნიშნა საათი.
        #expect(date("2026-11-30 09:05").kartuliTime(timeZone: tbilisi) == "09:05")
        #expect(date("2026-11-30 14:30").kartuliTime(timeZone: tbilisi) == "14:30")
        #expect(date("2026-11-30 00:00").kartuliTime(timeZone: tbilisi) == "00:00")
        #expect(date("2026-11-30 14:30").kartuliFormatted(includesTime: true, timeZone: tbilisi) ==
            "2026 წლის 30 ნოემბერი, 14:30")
    }
}

@Suite("Relative time / ფარდობითი დრო")
struct RelativeTests {
    let now = date("2026-11-30 14:30")

    func relative(_ text: String, numbers: KartuliNumberStyle = .digits) -> String {
        date(text).kartuliRelative(to: now, numbers: numbers, timeZone: tbilisi)
    }

    @Test func past() {
        // D4. / D4.
        #expect(relative("2026-11-30 14:29:30") == "ახლახან")
        #expect(relative("2026-11-30 14:25") == "5 წუთის წინ")
        #expect(relative("2026-11-30 13:30") == "1 საათის წინ")
        #expect(relative("2026-11-30 02:30") == "12 საათის წინ")
        #expect(relative("2026-11-29 10:00") == "გუშინ")
        #expect(relative("2026-11-28 10:00") == "გუშინწინ")
        #expect(relative("2026-11-26 10:00") == "4 დღის წინ")
        #expect(relative("2026-11-16 10:00") == "2 კვირის წინ")
        #expect(relative("2026-09-15 10:00") == "2 თვის წინ")
        #expect(relative("2024-11-01 10:00") == "2 წლის წინ")
    }

    @Test func future() {
        #expect(relative("2026-11-30 14:30:20") == "ახლავე")
        #expect(relative("2026-11-30 14:35") == "5 წუთში")
        #expect(relative("2026-11-30 16:30") == "2 საათში")
        #expect(relative("2026-12-01 16:00") == "ხვალ")
        #expect(relative("2026-12-02 16:00") == "ზეგ")
        #expect(relative("2026-12-03 16:00") == "3 დღეში")
        #expect(relative("2026-12-14 16:00") == "2 კვირაში")
        #expect(relative("2027-02-01 16:00") == "2 თვეში")
        #expect(relative("2028-12-01 16:00") == "2 წელიწადში")
    }

    @Test func words() {
        #expect(relative("2026-11-30 14:25", numbers: .words) == "ხუთი წუთის წინ")
        // Future: final ი dropped before -ში. / მომავალი: ბოლო ი იკვეცება.
        #expect(relative("2028-12-01 16:00", numbers: .words) == "ორ წელიწადში")
        #expect(relative("2026-11-30 14:35", numbers: .words) == "ხუთ წუთში")
        #expect(relative("2026-11-30 14:40", numbers: .words) == "ათ წუთში")
        #expect(relative("2026-11-30 14:38", numbers: .words) == "რვა წუთში")
        #expect(relative("2026-11-30 14:39", numbers: .words) == "ცხრა წუთში")
        #expect(relative("2026-11-30 15:31", numbers: .words) == "ერთ საათში")
    }
}

@Suite("Durations / ხანგრძლივობა")
struct DurationTests {
    @Test func full() {
        // D5: comma and „და“, zero parts left out. / D5: მძიმე და „და“, ნულები გამოტოვებული.
        #expect(kartuliDuration(seconds: 3930) == "1 საათი, 5 წუთი და 30 წამი")
        #expect(kartuliDuration(seconds: 7200) == "2 საათი")
        #expect(kartuliDuration(seconds: 330) == "5 წუთი და 30 წამი")
        #expect(kartuliDuration(seconds: 183_600) == "2 დღე და 3 საათი")
        #expect(kartuliDuration(seconds: 0) == "0 წამი")
        #expect(kartuliDuration(seconds: -90.7) == "1 წუთი და 30 წამი")
    }

    @Test func short() {
        #expect(kartuliDuration(seconds: 3930, style: .short) == "1 სთ 5 წთ 30 წმ")
        #expect(kartuliDuration(seconds: 183_600, style: .short) == "2 დღ 3 სთ")
    }
}
