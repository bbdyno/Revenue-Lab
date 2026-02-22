//
//  RevenueMetrics.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation

public struct RevenueMetrics: Equatable {
    public let monthlyRevenue: Double
    public let yearlyRevenue: Double
    public let mrr: Double
    public let arr: Double
    public let cac: Double
    public let ltv: Double

    public init(
        monthlyRevenue: Double,
        yearlyRevenue: Double,
        mrr: Double,
        arr: Double,
        cac: Double,
        ltv: Double
    ) {
        self.monthlyRevenue = monthlyRevenue
        self.yearlyRevenue = yearlyRevenue
        self.mrr = mrr
        self.arr = arr
        self.cac = cac
        self.ltv = ltv
    }
}
