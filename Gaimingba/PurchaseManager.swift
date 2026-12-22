import Foundation
import StoreKit
import SwiftUI

@MainActor
final class PurchaseManager: ObservableObject {
    static let productID = "com.yg.gaimingba.lifetime"

    @Published var product: Product?
    @Published var isPurchased = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { [weak self] in
            await self?.listenForTransactions()
        }
        Task { [weak self] in
            await self?.prepare()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    var displayPrice: String {
        product?.displayPrice ?? "¥2"
    }

    private func prepare() async {
        await loadProduct()
        await refreshEntitlements()
    }

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.productID])
            if let first = products.first {
                product = first
                errorMessage = nil
            } else if product == nil {
                errorMessage = "内购商品尚未就绪，请稍后重试。"
            }
        } catch {
            if product == nil {
                errorMessage = "暂时无法连接 App Store，请检查网络后重试。"
            }
        }
    }

    func purchase() async {
        guard !isPurchased else { return }
        guard let product else {
            await loadProduct()
            if product == nil {
                errorMessage = "内购商品尚未配置，请稍后再试。"
                return
            }
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    isPurchased = true
                    await transaction.finish()
                case .unverified:
                    errorMessage = "购买凭证校验未通过，请稍后重试。"
                }
            case .userCancelled:
                break
            case .pending:
                errorMessage = "购买正在等待确认，可稍后点“恢复购买”同步。"
            @unknown default:
                break
            }
        } catch {
            errorMessage = "购买未完成，请稍后重试。"
        }
    }

    func restore() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if !isPurchased {
                errorMessage = "没有找到已完成的购买记录。"
            }
        } catch {
            errorMessage = "恢复购买失败，请检查网络后重试。"
        }
    }

    private func refreshEntitlements() async {
        var owned = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID {
                owned = true
            }
        }
        isPurchased = owned
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
                if transaction.productID == Self.productID {
                    isPurchased = true
                }
                await transaction.finish()
            }
        }
    }
}
