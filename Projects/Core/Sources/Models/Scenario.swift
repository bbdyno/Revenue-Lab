//
//  Scenario.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation

public struct Scenario: Codable, Identifiable, Equatable {
    public let id: UUID
    public var name: String
    public var monthlyTraffic: Double
    public var conversionRate: Double
    public var pricePerSubscription: Double
    public var monthlyRetentionRate: Double
    public var customerAcquisitionCost: Double

    public init(
        id: UUID = UUID(),
        name: String,
        monthlyTraffic: Double,
        conversionRate: Double,
        pricePerSubscription: Double,
        monthlyRetentionRate: Double,
        customerAcquisitionCost: Double
    ) {
        self.id = id
        self.name = name
        self.monthlyTraffic = monthlyTraffic
        self.conversionRate = conversionRate
        self.pricePerSubscription = pricePerSubscription
        self.monthlyRetentionRate = monthlyRetentionRate
        self.customerAcquisitionCost = customerAcquisitionCost
    }
}

public extension Scenario {
    static var sample: Scenario {
        Scenario(
            name: "Starter Plan",
            monthlyTraffic: 10_000,
            conversionRate: 0.03,
            pricePerSubscription: 12.0,
            monthlyRetentionRate: 0.88,
            customerAcquisitionCost: 28.0
        )
    }
}
