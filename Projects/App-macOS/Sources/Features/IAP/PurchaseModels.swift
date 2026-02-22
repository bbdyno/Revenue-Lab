//
//  PurchaseModels.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation
import StoreKit

struct StoreProduct {
    let id: String
    let displayName: String
    let displayPrice: String
}

enum PurchaseOutcome: Equatable {
    case purchased
    case pending
    case cancelled
}

enum PurchaseErrorCategory: Equatable {
    case network
    case unavailable
    case notAllowed
    case verificationFailed
    case productUnavailable
    case unknown
}

@MainActor
protocol PurchaseManaging: AnyObject {
    var isProUnlocked: Bool { get }
    var onEntitlementChanged: ((Bool) -> Void)? { get set }

    func fetchProducts() async throws -> [StoreProduct]
    func purchase(productID: String) async throws -> PurchaseOutcome
    func restore() async throws -> Bool
    func refreshEntitlements() async
    func classify(error: Error) -> PurchaseErrorCategory
}
