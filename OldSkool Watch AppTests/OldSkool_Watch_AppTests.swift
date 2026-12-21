//
//  OldSkool_Watch_AppTests.swift
//  OldSkool Watch AppTests
//
//  Created by gamu on 5/7/2025.
//

import Foundation
import Testing
@testable import OldSkool_Watch_App

@MainActor
struct WidgetValueTests {

    @Test func healthWidgetsShowPlaceholdersWithoutData() {
        let service = HealthService()
        #expect(StepsWidget(service: service).value == "--")
        #expect(HeartRateWidget(service: service).value == "--")
        #expect(ActivityWidget(service: service).value == "--/--/--")
    }

    @Test func healthWidgetsShowRealValuesIncludingZero() {
        let service = HealthService()
        service.stepCount = 0
        service.heartRate = 61
        service.activeEnergyBurned = 120
        service.standHours = 3
        #expect(StepsWidget(service: service).value == "0")
        #expect(HeartRateWidget(service: service).value == "61bpm")
        #expect(ActivityWidget(service: service).value == "120/--/3")
    }

    @Test func stockWidgetsShowTheirOwnTicker() {
        let service = StockService()
        service.prices = ["AXQ.AX": "2.42"]
        let axq = StockWidget(service: service, ticker: "AXQ.AX")
        let bhp = StockWidget(service: service, ticker: "BHP.AX")
        #expect(axq.label == "AXQ")
        #expect(axq.value == "$2.42")
        #expect(bhp.label == "BHP")
        #expect(bhp.value == "--")
    }

    @Test func weatherWidgetShowsPlaceholderBeforeLoading() {
        #expect(WeatherWidget(service: OldSkoolWeatherService()).value == "--")
    }
}

struct AppSettingsTests {

    @Test func tickersAreUppercasedWithoutSpaces() {
        #expect(AppSettings.normalizedTicker(" axq.ax ") == "AXQ.AX")
        #expect(AppSettings.normalizedTicker("brk b") == "BRKB")
    }

    @Test func stockLabelDropsExchangeAndFitsFourCharacters() {
        #expect(AppSettings.stockLabel(for: "AXQ.AX") == "AXQ")
        #expect(AppSettings.stockLabel(for: "AAPL") == "AAPL")
        #expect(AppSettings.stockLabel(for: "GOOGL") == "GOOG")
    }
}

struct RowLayoutTests {

    /// Empty defaults, so tests never read the app's real settings
    private func emptyDefaults() -> UserDefaults {
        let name = "RowLayoutTests-\(UUID())"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func firstLaunchShowsEveryRowWithDefaultStock() {
        let layout = RowLayout(storedValue: "", defaults: emptyDefaults())
        #expect(layout.rows.map(\.kind) == WidgetKind.allCases)
        #expect(layout.stockTickers == ["AXQ.AX"])
    }

    @Test func olderSettingsCarryOver() {
        let defaults = emptyDefaults()
        defaults.set("BHP.AX", forKey: AppSettings.Legacy.stockTickerKey)
        defaults.set("battery,system", forKey: AppSettings.Legacy.hiddenWidgetsKey)
        let layout = RowLayout(storedValue: "", defaults: defaults)
        #expect(layout.rows.map(\.kind) == [.time, .date, .weather, .steps, .heartRate, .activity, .stock])
        #expect(layout.stockTickers == ["BHP.AX"])
    }

    @Test func layoutSurvivesStorage() {
        var layout = RowLayout(rows: [RowConfig(kind: .time), RowConfig(kind: .date)])
        layout.add(.stock, ticker: "bhp.ax")
        layout.move(fromOffsets: [layout.rows.count - 1], toOffset: 0)
        let restored = RowLayout(storedValue: layout.storedValue, defaults: emptyDefaults())
        #expect(restored == layout)
        #expect(restored.rows.first?.ticker == "BHP.AX")
    }

    @Test func nonStockRowsAppearOnlyOnce() {
        var layout = RowLayout(rows: [RowConfig(kind: .time)])
        #expect(!layout.canAdd(.time))
        let result1 = layout.add(.time)
        #expect(!result1)
        let result2 = layout.add(.date)
        #expect(result2)
        #expect(layout.rows.count == 2)
    }

    @Test func stocksNeedUniqueTickersAndStopAtTheLimit() {
        var layout = RowLayout(rows: [])
        let result3 = layout.add(.stock)
        #expect(!result3)
        let result4 = layout.add(.stock, ticker: "  ")
        #expect(!result4)
        let result5 = layout.add(.stock, ticker: "AXQ.AX")
        #expect(result5)
        let result6 = layout.add(.stock, ticker: "axq.ax")
        #expect(!result6)
        #expect(layout.tickerProblem("axq.ax") == "AXQ.AX is already shown")
        let result7 = layout.add(.stock, ticker: "BHP.AX")
        #expect(result7)
        let result8 = layout.add(.stock, ticker: "CBA.AX")
        #expect(result8)
        let result9 = layout.add(.stock, ticker: "WES.AX")
        #expect(result9)
        #expect(!layout.canAdd(.stock))
        let result10 = layout.add(.stock, ticker: "NAB.AX")
        #expect(!result10)
        #expect(layout.stockTickers.count == RowLayout.maxStocks)
    }

    @Test func standardLayoutIgnoresRowIDs() {
        #expect(RowLayout.standard().isStandard)
        var layout = RowLayout.standard()
        layout.move(fromOffsets: IndexSet(integer: 0), toOffset: 2)
        #expect(!layout.isStandard)
    }

    @Test func layoutStopsAtTenRows() {
        var layout = RowLayout.standard()
        layout.add(.stock, ticker: "ANT")
        #expect(layout.rows.count == RowLayout.maxRows)
        #expect(layout.isFull)
        #expect(layout.addableKinds.isEmpty)
        let added = layout.add(.stock, ticker: "BHP.AX")
        #expect(!added)
    }

    @Test func tickerCanBeChangedButNotToOneAlreadyShown() {
        var layout = RowLayout(rows: [])
        layout.add(.stock, ticker: "AXQ.AX")
        layout.add(.stock, ticker: "BHP.AX")
        let first = layout.rows[0].id
        let result13 = layout.setTicker("BHP.AX", forRow: first)
        #expect(!result13)
        let result14 = layout.setTicker("AXQ.AX", forRow: first)
        #expect(result14)
        let result15 = layout.setTicker("cba.ax", forRow: first)
        #expect(result15)
        #expect(layout.stockTickers == ["CBA.AX", "BHP.AX"])
    }

    @Test func rowsMoveUpAndDownWithinBounds() {
        var layout = RowLayout(rows: [RowConfig(kind: .time), RowConfig(kind: .date), RowConfig(kind: .steps)])
        let steps = layout.rows[2].id
        layout.move(rowWithID: steps, by: -1)
        #expect(layout.rows.map(\.kind) == [.time, .steps, .date])
        layout.move(rowWithID: steps, by: -1)
        layout.move(rowWithID: steps, by: -1)
        #expect(layout.rows.map(\.kind) == [.steps, .time, .date])
        layout.remove(rowWithID: steps)
        #expect(layout.rows.map(\.kind) == [.time, .date])
        #expect(layout.canAdd(.steps))
    }
}

struct WidgetSnapshotTests {

    private func rows(_ count: Int) -> [WidgetSnapshot.Row] {
        (1...count).map { WidgetSnapshot.Row(kind: "stock", label: "R\($0)", symbol: "", value: "\($0)") }
    }

    @Test func pagesSplitRowsIntoThrees() {
        let snapshot = WidgetSnapshot(rows: rows(7), updated: .now)
        #expect(snapshot.rows(onPage: 0).map(\.label) == ["R1", "R2", "R3"])
        #expect(snapshot.rows(onPage: 1).map(\.label) == ["R4", "R5", "R6"])
        #expect(snapshot.rows(onPage: 2).map(\.label) == ["R7"])
        #expect(snapshot.rows(onPage: 3).isEmpty)
    }

    @Test func snapshotSurvivesStorage() {
        let name = "WidgetSnapshotTests-\(UUID())"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        let snapshot = WidgetSnapshot(rows: rows(2), updated: Date(timeIntervalSince1970: 1000))
        snapshot.save(to: defaults)
        #expect(WidgetSnapshot.load(from: defaults) == snapshot)
    }
}
