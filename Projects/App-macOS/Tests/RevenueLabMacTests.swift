//
//  RevenueLabMacTests.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import XCTest
@testable import RevenueLabMac

@MainActor
final class RevenueLabMacTests: XCTestCase {
    func testPurchaseManagerClassifyVerificationError() {
        let category = PurchaseManager.shared.classify(
            error: PurchaseManager.PurchaseManagerError.failedVerification
        )
        XCTAssertEqual(category, .verificationFailed)
    }

    func testPurchaseManagerClassifyProductNotLoadedError() {
        let category = PurchaseManager.shared.classify(
            error: PurchaseManager.PurchaseManagerError.productNotLoaded
        )
        XCTAssertEqual(category, .productUnavailable)
    }

    func testPurchaseManagerClassifyNetworkError() {
        let category = PurchaseManager.shared.classify(
            error: URLError(.networkConnectionLost)
        )
        XCTAssertEqual(category, .network)
    }
}
