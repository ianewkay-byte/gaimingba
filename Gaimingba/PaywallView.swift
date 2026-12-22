import SwiftUI
import Foundation

struct PaywallView: View {
    @ObservedObject var purchases: PurchaseManager
    let onClose: () -> Void

    private let privacyURL = URL(string: "https://github.com/ianewkay-byte/gaimingba/blob/main/PRIVACY.md")!
    private let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    var body: some View {
        ZStack {
            BackgroundView()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    if purchases.isPurchased {
                        unlockedView
                    } else {
                        offerView
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)
                .padding(.bottom, 46)
            }
        }
        .onAppear {
            Task { await purchases.loadProduct() }
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.ink)
                    .frame(width: 44, height: 44)
                    .background(Color.surface)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.line, lineWidth: 1))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text("UNLOCK")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.gold)
                Text("永久解锁")
                    .font(.serif(20))
                    .foregroundColor(.ink)
            }
            Spacer(minLength: 8)
        }
    }

    private var offerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                Text("ONE-TIME UNLOCK")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(.gold)
                Text("Unlock every name,\nforever.")
                    .font(.serif(38))
                    .lineSpacing(2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.ink)
                    .padding(.top, 12)
                Text("一次购买，永久解锁全部起名、换一批与详解。")
                    .font(.system(size: 13))
                    .lineSpacing(5)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.muted)
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 26)
            .padding(.bottom, 20)

            priceCard
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 14) {
                featureRow("无限次生成", "Unlimited name generations")
                featureRow("全部详解", "Every detail, every batch")
                featureRow("永久有效", "One purchase. Yours for good.")
            }
            .padding(18)
            .cardStyle(radius: 22, padding: 18)
            .padding(.top, 14)

            Button {
                Task { await purchases.purchase() }
            } label: {
                HStack(spacing: 10) {
                    if purchases.isLoading {
                        ProgressView()
                            .tint(Color.dynamic(light: "#F5EFE4", dark: "#111512"))
                    } else {
                        Text("永久解锁 · \(purchases.displayPrice)")
                            .font(.system(size: 16, weight: .bold))
                            .tracking(0.4)
                        Text("→")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(.gold)
                    }
                }
                .foregroundColor(Color.dynamic(light: "#F5EFE4", dark: "#111512"))
                .frame(maxWidth: .infinity)
                .frame(height: 55)
                .background(
                    LinearGradient(
                        colors: [Color.dynamic(light: "#20241F", dark: "#F3EEE2"), Color.dynamic(light: "#3A3D32", dark: "#E7E1D4")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 7)
            }
            .buttonStyle(PressableButtonStyle())
            .disabled(purchases.isLoading)
            .opacity(purchases.isLoading ? 0.8 : 1)
            .padding(.top, 18)

            if let message = purchases.errorMessage {
                Text(message)
                    .font(.system(size: 12))
                    .lineSpacing(4)
                    .foregroundColor(.seal)
                    .padding(.horizontal, 4)
                    .padding(.top, 10)
            }

            Button {
                Task { await purchases.restore() }
            } label: {
                Text("恢复购买")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.ink2)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)

            Text("非订阅 · 一次付费 · 通过 App Store 结算")
                .font(.system(size: 10))
                .foregroundColor(.muted)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)

            HStack(spacing: 18) {
                Link("隐私政策", destination: privacyURL)
                Link("使用条款", destination: termsURL)
            }
            .font(.system(size: 11))
            .foregroundColor(.muted)
            .frame(maxWidth: .infinity)
            .padding(.top, 16)
        }
    }

    private var priceCard: some View {
        VStack(spacing: 0) {
            Text("LIFETIME ACCESS")
                .font(.system(size: 10, weight: .bold))
                .tracking(1.6)
                .foregroundColor(Color(hex: "#D6AE6A"))
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(purchases.displayPrice)
                    .font(.serif(48, weight: .semibold))
                    .foregroundColor(Color(hex: "#F8F2E6"))
                Text("/ once")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.55))
            }
            .padding(.top, 8)
            Text("永久解锁全部功能，无续费。")
                .font(.system(size: 12))
                .foregroundColor(Color.white.opacity(0.68))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .padding(.horizontal, 16)
        .background(
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#2A352D"), Color(hex: "#17201B")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(hex: "#D6AE6A").opacity(0.20), Color.clear],
                    center: .topTrailing,
                    startRadius: 0,
                    endRadius: 220
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.white.opacity(0.06), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.18), radius: 16, x: 0, y: 9)
    }

    private func featureRow(_ title: String, _ subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 17))
                .foregroundColor(.jade)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.ink)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(.muted)
            }
            Spacer(minLength: 0)
        }
    }

    private var unlockedView: some View {
        VStack(spacing: 0) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 54))
                .foregroundColor(.seal)
                .padding(.top, 70)
                .padding(.bottom, 22)
            Text("The full studio is yours.")
                .font(.serif(30))
                .multilineTextAlignment(.center)
                .foregroundColor(.ink)
                .padding(.horizontal, 18)
            Text("已永久解锁，全部起名、换一批与详解功能开放使用。")
                .font(.system(size: 14))
                .lineSpacing(5)
                .multilineTextAlignment(.center)
                .foregroundColor(.muted)
                .padding(.horizontal, 26)
                .padding(.top, 12)
            Button(action: onClose) {
                Text("开始起名")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.paper)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color.ink)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())
            .padding(.horizontal, 16)
            .padding(.top, 28)
        }
        .frame(maxWidth: .infinity)
    }
}
