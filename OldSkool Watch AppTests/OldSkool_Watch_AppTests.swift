//
//  OldSkool_Watch_AppTests.swift
//  OldSkool Watch AppTests
//
//  Created by gamu on 5/7/2025.
//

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

    @Test func stockWidgetOnlyAddsDollarSignToPrices() {
        let service = StockService(symbol: "AXQ.AX")
        #expect(StockWidget(service: service).value == "--")
        service.price = "8.42"
        #expect(StockWidget(service: service).value == "$8.42")
    }

    @Test func changingTickerClearsOldPriceAndRelabelsRow() {
        let service = StockService(symbol: "AXQ.AX")
        service.price = "2.42"
        service.setSymbol("BHP.AX")
        #expect(StockWidget(service: service).value == "--")
        #expect(StockWidget(service: service).label == "BHP")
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

    @Test func hiddenRowsRoundTripAndIgnoreUnknownValues() {
        let hidden: Set<WidgetKind> = [.stock, .battery]
        let stored = AppSettings.storedValue(forHidden: hidden)
        #expect(stored == "battery,stock")
        #expect(AppSettings.hiddenWidgets(from: stored) == hidden)
        #expect(AppSettings.hiddenWidgets(from: "stock,removedRow") == [.stock])
        #expect(AppSettings.hiddenWidgets(from: "").isEmpty)
    }
}
