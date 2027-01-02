import XCTest
@testable import JiugongCore

final class EngineTests: XCTestCase {
    let me = Destiny(BirthDate(year: 2006, month: 1, day: 14))

    func testBase() {
        XCTAssertEqual(me.base, Triple(8, 1, 5))
        XCTAssertEqual(me.lifeNumber, 5)
        let other = Destiny(BirthDate(year: 1996, month: 12, day: 19))
        XCTAssertEqual(other.base, Triple(7, 3, 1))
    }

    func testNatal() {
        XCTAssertEqual(me.natal.map(\.text), [
            "5宮 壞3因8", "4宮 壞10因5", "3宮 壞12因7", "2宮 好2因9", "1宮 壞11因4", "12宮 正11因7",
            "11宮 壞8因3", "10宮 好10因5", "9宮 好12因7", "8宮 壞9因2", "7宮 壞4因11", "6宮 正5因7",
        ])
        XCTAssertEqual(me.natal[0].triple, Triple(9, 2, 6))
    }

    func testAnnual() {
        XCTAssertEqual(me.annual(2017).text, "5宮 壞3因8")
        XCTAssertEqual(me.annual(2028).text, "6宮 正5因7")
        XCTAssertEqual(me.annual(2029).text, "5宮 壞3因8")
        XCTAssertEqual(me.annual(2005).text, "5宮 壞3因8")
        XCTAssertEqual(me.annual(2035).text, me.annual(2023).text)
        XCTAssertEqual(me.annual(2026).text, "8宮 壞9因2")
    }

    func testLuck() {
        let p = me.luckPeriods(count: 4)
        XCTAssertEqual(p.map(\.span), ["2006–2009", "2010–2018", "2019–2027", "2028–2036"])
        XCTAssertEqual(p.map(\.row.text), ["4宮 壞10因5", "12宮 正11因7", "3宮 壞12因7", "6宮 正5因7"])
        XCTAssertEqual(me.luckPeriod(for: 2026).span, "2019–2027")

        // 2006-01-14｜2019–2027 大運十二宮 + 方法 B 內部引動
        let lc1 = me.luckChart(for: 2026)
        XCTAssertEqual(lc1.map(\.text), [
            "5宮 壞12因7", "4宮 好2因9", "3宮 壞11因4", "2宮 正11因7", "1宮 壞8因3", "12宮 好10因5",
            "11宮 好12因7", "10宮 壞9因2", "9宮 壞4因11", "8宮 正5因7", "7宮 壞3因8", "6宮 壞10因5",
        ])
        XCTAssertEqual(me.triggered(in: lc1, by: 5).map(\.text), ["12宮 好10因5", "8宮 正5因7", "6宮 壞10因5"])
        XCTAssertEqual(me.triggered(in: lc1, by: 10).map(\.text), ["12宮 好10因5", "6宮 壞10因5"])
        XCTAssertEqual(me.triggered(in: lc1, by: 3).map(\.text), ["1宮 壞8因3", "7宮 壞3因8"])
        XCTAssertTrue(me.triggered(in: lc1, by: 1).isEmpty)
        XCTAssertTrue(me.triggered(in: lc1, by: 6).isEmpty)

        // 2006-01-14｜2028–2036 大運十二宮 + 方法 B 內部引動
        let lc2 = me.luckChart(for: 2029)
        XCTAssertEqual(lc2.map(\.text), [
            "5宮 正5因7", "4宮 壞3因8", "3宮 壞10因5", "2宮 壞12因7", "1宮 好2因9", "12宮 壞11因4",
            "11宮 正11因7", "10宮 壞8因3", "9宮 好10因5", "8宮 好12因7", "7宮 壞9因2", "6宮 壞4因11",
        ])
        XCTAssertEqual(me.triggered(in: lc2, by: 9).map(\.text), ["1宮 好2因9", "7宮 壞9因2"])
        XCTAssertEqual(me.triggered(in: lc2, by: 5).map(\.text), ["5宮 正5因7", "3宮 壞10因5", "9宮 好10因5"])
        XCTAssertTrue(me.triggered(in: lc2, by: 1).isEmpty)
        XCTAssertTrue(me.triggered(in: lc2, by: 6).isEmpty)

        // 2007-01-23｜2019–2027 大運十二宮 + 方法 B 內部引動
        let d2 = Destiny(BirthDate(year: 2007, month: 1, day: 23))
        let lc3 = d2.luckChart(for: 2019)
        XCTAssertEqual(Array(lc3.prefix(6)).map(\.text), [
            "6宮 好8因12", "5宮 正9因12", "4宮 好4因12", "3宮 好2因6", "2宮 壞8因4", "1宮 好6因10",
        ])
        XCTAssertEqual(d2.triggered(in: lc3, by: 6).map(\.text), ["3宮 好2因6", "1宮 好6因10", "9宮 好6因2", "7宮 壞10因6"])
    }

    func testMonth() {
        // 2006-01-14 2026 年：流年 8宮 (6;11;3) → 流年靈數 2 → 本命第 2 列起
        let m2026 = me.monthChart(2026)
        XCTAssertEqual(m2026.map(\.text), [
            "4宮 壞10因5", "3宮 壞12因7", "2宮 好2因9", "1宮 壞11因4", "12宮 正11因7", "11宮 壞8因3",
            "10宮 好10因5", "9宮 好12因7", "8宮 壞9因2", "7宮 壞4因11", "6宮 正5因7", "5宮 壞3因8",
        ])
        XCTAssertEqual(me.month(1, of: 2026).triple, Triple(10, 3, 7))
        XCTAssertEqual(me.triggered(by: m2026[0].palace).map(\.text), ["1宮 壞11因4", "7宮 壞4因11"])
        XCTAssertTrue(me.triggered(by: m2026[10].palace).isEmpty)

        // 2006-01-14 2024 年：流年靈數 5 → 第 5 列起
        XCTAssertEqual(Array(me.monthChart(2024).prefix(4)).map(\.text), [
            "1宮 壞11因4", "12宮 正11因7", "11宮 壞8因3", "10宮 好10因5",
        ])
        // 2006-01-14 2027 年：流年靈數 5 → 1月 1宮 壞11因4（無引動）
        XCTAssertEqual(me.month(1, of: 2027).text, "1宮 壞11因4")
        XCTAssertTrue(me.triggered(by: me.month(1, of: 2027).palace).isEmpty)

        // 2007-01-23
        let d2 = Destiny(BirthDate(year: 2007, month: 1, day: 23))
        XCTAssertEqual(d2.month(1, of: 2026).text, "4宮 好8因12")
        XCTAssertEqual(d2.month(1, of: 2027).text, "1宮 好2因6")
        XCTAssertEqual(d2.month(1, of: 2028).text, "1宮 好2因6")

        // 2008-06-20
        let d3 = Destiny(BirthDate(year: 2008, month: 6, day: 20))
        XCTAssertEqual(d3.month(1, of: 2027).text, "1宮 壞2因9")
    }

    func testDay() {
        XCTAssertEqual(me.dayPalace(month: 8, day: 17), 10)
        XCTAssertEqual(me.nightPalace(month: 8, day: 17), 3)
        // 靈數 7 的人（2006-01-16 → 8；1；7 → 7）在 3 月 4 日
        let seven = Destiny(BirthDate(year: 2006, month: 1, day: 16))
        XCTAssertEqual(seven.lifeNumber, 7)
        XCTAssertEqual(seven.dayPalace(month: 3, day: 4), 12)
        XCTAssertEqual(seven.nightPalace(month: 3, day: 4), 5)
    }

    func testComposite() {
        let c = me.composite(with: Destiny(BirthDate(year: 2007, month: 1, day: 23)))
        XCTAssertEqual(c.base, Triple(5, 2, 10))
        XCTAssertEqual(c.lifeNumber, 8)
        XCTAssertEqual(c.rows.map(\.text), [
            "8宮 正11因7", "7宮 好4因7", "6宮 正1因3", "5宮 好11因8", "4宮 好10因1", "3宮 好3因12",
            "2宮 正5因7", "1宮 好4因7", "12宮 好9因6", "11宮 好8因11", "10宮 壞10因1", "9宮 壞12因3",
        ])
    }

    func testEveryLifeNumberLuckStartsAtBirth() {
        for y in 1950...2030 {
            let d = Destiny(BirthDate(year: y, month: 3, day: 7))
            let p = d.luckPeriods(count: 3)
            XCTAssertEqual(p[0].start, y)
            XCTAssertTrue(p[0].end - p[0].start <= 8)
            XCTAssertEqual(p[1].start, p[0].end + 1)
            XCTAssertEqual(p[1].end - p[1].start, 8)
            XCTAssertFalse(Lore.explain(d.natal[0]).isEmpty)
        }
    }
}
