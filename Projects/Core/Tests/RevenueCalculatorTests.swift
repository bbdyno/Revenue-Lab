//
//  RevenueCalculatorTests.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import XCTest
@testable import RevenueLabCore

final class RevenueCalculatorTests: XCTestCase {
    func testCalculateMonthlyAndYearlyRevenue() {
        let scenario = Scenario(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            name: "Test",
            monthlyTraffic: 1_000,
            conversionRate: 0.05,
            pricePerSubscription: 10,
            monthlyRetentionRate: 0.9,
            customerAcquisitionCost: 30
        )

        let result = RevenueCalculator.calculate(for: scenario)

        XCTAssertEqual(result.monthlyRevenue, 500, accuracy: 0.0001)
        XCTAssertEqual(result.yearlyRevenue, 6_000, accuracy: 0.0001)
        XCTAssertEqual(result.mrr, 500, accuracy: 0.0001)
        XCTAssertEqual(result.arr, 6_000, accuracy: 0.0001)
    }

    func testCalculateLTVWithRetention() {
        let scenario = Scenario(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            name: "Test",
            monthlyTraffic: 1_000,
            conversionRate: 0.02,
            pricePerSubscription: 20,
            monthlyRetentionRate: 0.8,
            customerAcquisitionCost: 15
        )

        let result = RevenueCalculator.calculate(for: scenario)

        XCTAssertEqual(result.ltv, 100, accuracy: 0.0001)
        XCTAssertEqual(result.cac, 15, accuracy: 0.0001)
    }
}
