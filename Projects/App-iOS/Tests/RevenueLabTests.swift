//
//  RevenueLabTests.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import XCTest
@testable import RevenueLab

@MainActor
final class RevenueLabTests: XCTestCase {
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
            error: URLError(.notConnectedToInternet)
        )
        XCTAssertEqual(category, .network)
    }

    func testSettingsViewControllerUsesInjectedPurchaseManager() {
        let refreshExpectation = expectation(description: "refreshEntitlements called")
        let fetchExpectation = expectation(description: "fetchProducts called")
        let mock = MockPurchaseManager(
            refreshExpectation: refreshExpectation,
            fetchExpectation: fetchExpectation
        )

        let viewController = SettingsViewController(purchaseManager: mock)
        _ = viewController.view

        wait(for: [refreshExpectation, fetchExpectation], timeout: 1.0)
    }
}

@MainActor
private final class MockPurchaseManager: PurchaseManaging {
    var isProUnlocked: Bool = false
    var onEntitlementChanged: ((Bool) -> Void)?

    private let refreshExpectation: XCTestExpectation
    private let fetchExpectation: XCTestExpectation

    init(refreshExpectation: XCTestExpectation, fetchExpectation: XCTestExpectation) {
        self.refreshExpectation = refreshExpectation
        self.fetchExpectation = fetchExpectation
    }

    func fetchProducts() async throws -> [StoreProduct] {
        fetchExpectation.fulfill()
        return []
    }

    func purchase(productID: String) async throws -> PurchaseOutcome {
        .cancelled
    }

    func restore() async throws -> Bool {
        false
    }

    func refreshEntitlements() async {
        refreshExpectation.fulfill()
    }

    func classify(error: Error) -> PurchaseErrorCategory {
        .unknown
    }
}
