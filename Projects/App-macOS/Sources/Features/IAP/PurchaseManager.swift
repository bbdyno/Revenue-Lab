//
//  PurchaseManager.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation
import StoreKit

@MainActor
final class PurchaseManager: PurchaseManaging {
    enum PurchaseManagerError: Error {
        case failedVerification
        case productNotLoaded
    }

    static let shared = PurchaseManager()

    var onEntitlementChanged: ((Bool) -> Void)?

    private let productIDs = IAPProductIDs.all
    private let entitlementCacheKey = "RevenueLabMac.ProEntitlement"
    private let userDefaults: UserDefaults

    private var productsByID: [String: Product] = [:]
    private var updatesTask: Task<Void, Never>?

    private(set) var isProUnlocked: Bool {
        didSet {
            guard oldValue != isProUnlocked else { return }
            userDefaults.set(isProUnlocked, forKey: entitlementCacheKey)
            onEntitlementChanged?(isProUnlocked)
        }
    }

    private init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.isProUnlocked = userDefaults.bool(forKey: entitlementCacheKey)

        updatesTask = observeTransactionUpdates()

        Task {
            await refreshEntitlements()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    func fetchProducts() async throws -> [StoreProduct] {
        let products = try await Product.products(for: productIDs).sorted { $0.price < $1.price }
        productsByID = Dictionary(uniqueKeysWithValues: products.map { ($0.id, $0) })
        return products.map { product in
            StoreProduct(
                id: product.id,
                displayName: product.displayName,
                displayPrice: product.displayPrice
            )
        }
    }

    func purchase(productID: String) async throws -> PurchaseOutcome {
        guard let product = try await loadProduct(by: productID) else {
            throw PurchaseManagerError.productNotLoaded
        }

        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try verify(verification)
            await transaction.finish()
            await refreshEntitlements()
            return .purchased
        case .pending:
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            return .cancelled
        }
    }

    func restore() async throws -> Bool {
        try await AppStore.sync()
        await refreshEntitlements()
        return isProUnlocked
    }

    func refreshEntitlements() async {
        var hasPro = false

        for await result in Transaction.currentEntitlements {
            guard let transaction = try? verify(result) else { continue }
            guard productIDs.contains(transaction.productID) else { continue }
            guard transaction.revocationDate == nil else { continue }
            guard transaction.isUpgraded == false else { continue }

            if let expirationDate = transaction.expirationDate, expirationDate < Date() {
                continue
            }

            hasPro = true
            break
        }

        isProUnlocked = hasPro
    }

    func classify(error: Error) -> PurchaseErrorCategory {
        if let managerError = error as? PurchaseManagerError {
            switch managerError {
            case .failedVerification:
                return .verificationFailed
            case .productNotLoaded:
                return .productUnavailable
            }
        }

        if error is URLError {
            return .network
        }

        if let storeKitError = error as? StoreKitError {
            switch storeKitError {
            case .networkError:
                return .network
            case .notAvailableInStorefront:
                return .unavailable
            case .notEntitled:
                return .notAllowed
            default:
                return .unknown
            }
        }

        return .unknown
    }

    private func loadProduct(by id: String) async throws -> Product? {
        if let cached = productsByID[id] {
            return cached
        }

        _ = try await fetchProducts()
        return productsByID[id]
    }

    private func observeTransactionUpdates() -> Task<Void, Never> {
        Task.detached(priority: .background) { [weak self] in
            for await update in Transaction.updates {
                guard let self else { return }
                await self.handleTransactionUpdate(update)
            }
        }
    }

    private func handleTransactionUpdate(_ update: VerificationResult<Transaction>) async {
        guard let transaction = try? verify(update) else { return }

        if productIDs.contains(transaction.productID) {
            await transaction.finish()
        }

        await refreshEntitlements()
    }

    private func verify<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let signedType):
            return signedType
        case .unverified:
            throw PurchaseManagerError.failedVerification
        }
    }
}
