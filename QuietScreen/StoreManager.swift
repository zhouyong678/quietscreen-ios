import StoreKit

final class StoreManager: ObservableObject {
    // One-time purchase paywall (enable for App Store release).
    static let ENFORCE_PAYWALL = true
    static let productID = "com.quietscreen.ios.pro.lifetime"
    static let freeChecklistLimit = 2

    @Published private(set) var isPro = false
    @Published private(set) var displayPrice = "$2.99"
    @Published var statusMessage = ""

    private var product: Product?

    init() {
        Task {
            await restore()
            await loadProduct()
        }
    }

    func isProEffective() -> Bool {
        !Self.ENFORCE_PAYWALL || isPro
    }

    @MainActor
    private func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            if let first = products.first {
                product = first
                displayPrice = first.displayPrice
            } else {
                statusMessage = "Product not configured in App Store Connect yet."
            }
        } catch {
            statusMessage = "Unable to load product."
        }
    }

    func restore() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID,
               transaction.revocationDate == nil {
                unlocked = true
                break
            }
        }
        await MainActor.run {
            isPro = unlocked
            if unlocked { statusMessage = "Pro restored." }
        }
    }

    @MainActor
    func purchase() async {
        guard let product else {
            statusMessage = "Product not configured in App Store Connect yet."
            return
        }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    isPro = true
                    statusMessage = "Pro unlocked. Thank you."
                    await transaction.finish()
                } else {
                    statusMessage = "Purchase could not be verified."
                }
            case .userCancelled:
                statusMessage = ""
            case .pending:
                statusMessage = "Purchase pending approval."
            @unknown default:
                statusMessage = "Unknown purchase state."
            }
        } catch {
            statusMessage = "Purchase failed: \(error.localizedDescription)"
        }
    }
}
