//
//  RevenueCalculator.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation

public enum RevenueCalculator {
    public static func calculate(for scenario: Scenario) -> RevenueMetrics {
        let newCustomers = scenario.monthlyTraffic * scenario.conversionRate
        let monthlyRevenue = newCustomers * scenario.pricePerSubscription
        let yearlyRevenue = monthlyRevenue * 12.0

        let churnRate = max(0.0, 1.0 - scenario.monthlyRetentionRate)
        let lifetimeMonths = churnRate > 0 ? min(1.0 / churnRate, 120.0) : 120.0
        let ltv = scenario.pricePerSubscription * lifetimeMonths

        return RevenueMetrics(
            monthlyRevenue: monthlyRevenue,
            yearlyRevenue: yearlyRevenue,
            mrr: monthlyRevenue,
            arr: yearlyRevenue,
            cac: scenario.customerAcquisitionCost,
            ltv: ltv
        )
    }
}
