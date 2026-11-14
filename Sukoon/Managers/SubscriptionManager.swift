import Foundation
import StoreKit

@MainActor
final class SubscriptionManager: ObservableObject {
    static let monthlyProductID = "sukoon.premium.monthly"
    static let yearlyProductID = "sukoon.premium.yearly"
    static let allProductIDs: Set<String> = [monthlyProductID, yearlyProductID]

    enum Plan {
        case monthly, yearly
    }

    @Published var monthly: Product?
    @Published var yearly: Product?
    @Published var isSubscribed = false
    @Published var isLoading = true
    @Published var purchaseError: String?

    /// Debug-only bypass so the app can be tested on-device before the
    /// App Store products exist. Compiled out of Release builds entirely.
    #if DEBUG
    @Published var debugUnlocked = UserDefaults.standard.bool(forKey: "sukoon.debugUnlocked")
    #endif

    /// The gate the rest of the app checks.
    var hasAccess: Bool {
        #if DEBUG
        return isSubscribed || debugUnlocked
        #else
        return isSubscribed
        #endif
    }

    #if DEBUG
    func unlockForTesting() {
        debugUnlocked = true
        UserDefaults.standard.set(true, forKey: "sukoon.debugUnlocked")
    }
    #endif

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                if case .verified(let transaction) = update {
                    await transaction.finish()
                    await self?.refreshStatus()
                }
            }
        }
        Task {
            await load()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    func product(for plan: Plan) -> Product? {
        plan == .monthly ? monthly : yearly
    }

    func load() async {
        isLoading = true
        if let products = try? await Product.products(for: Self.allProductIDs) {
            monthly = products.first { $0.id == Self.monthlyProductID }
            yearly = products.first { $0.id == Self.yearlyProductID }
        }
        await refreshStatus()
        isLoading = false
    }

    func refreshStatus() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               Self.allProductIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                isSubscribed = true
                return
            }
        }
        isSubscribed = false
    }

    func purchase(_ plan: Plan) async {
        guard let product = product(for: plan) else { return }
        purchaseError = nil
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                }
                await refreshStatus()
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    func restore() async {
        try? await AppStore.sync()
        await refreshStatus()
    }

    // MARK: - Display helpers

    /// e.g. "$8.75/mo" — what the annual plan costs per month.
    var yearlyPerMonthText: String? {
        guard let yearly else { return nil }
        let perMonth = yearly.price / 12
        return yearly.priceFormatStyle.format(perMonth)
    }

    /// e.g. "$131.88" — 12 months at the monthly price (the "original" annual cost).
    var yearlyOriginalText: String? {
        guard let monthly else { return nil }
        return monthly.priceFormatStyle.format(monthly.price * 12)
    }

    /// e.g. 20 — percent saved by going annual instead of monthly.
    var yearlySavingsPercent: Int? {
        guard let monthly, let yearly else { return nil }
        let full = NSDecimalNumber(decimal: monthly.price * 12).doubleValue
        let annual = NSDecimalNumber(decimal: yearly.price).doubleValue
        guard full > 0, annual < full else { return nil }
        return Int(((1 - annual / full) * 100).rounded())
    }
}
