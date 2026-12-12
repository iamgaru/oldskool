//
//  OldSkool_Watch_AppTests.swift
//  OldSkool Watch AppTests
//
//  Created by gamu on 5/7/2025.
//

import Testing
@testable import OldSkool_Watch_App

@MainActor
struct OldSkool_Watch_AppTests {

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
        let service = StockService()
        #expect(StockWidget(service: service).value == "--")
        service.stockPrice = "8.42"
        #expect(StockWidget(service: service).value == "$8.42")
    }

    @Test func weatherWidgetShowsPlaceholderBeforeLoading() {
        #expect(WeatherWidget(service: OldSkoolWeatherService()).value == "--")
    }
}
