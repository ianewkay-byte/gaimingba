import SwiftUI
import Foundation

struct AboutView: View {
    let onBack: () -> Void

    @Environment(\.openURL) private var openURL

    private let sourceURL = URL(string: "https://github.com/ianewkay-byte/gaimingba")!

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.1.0"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                hero
                developerCard
                    .padding(.top, 24)
                quoteCard
                    .padding(.top, 14)
                detailsCard
                    .padding(.top, 14)
                footer
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 54)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            RoundBackButton(action: onBack)
            VStack(alignment: .leading, spacing: 4) {
                Text("ABOUT")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1.4)
                    .foregroundColor(.gold)
                Text("关于")
                    .font(.serif(20))
                    .foregroundColor(.ink)
            }
            Spacer(minLength: 8)
        }
    }

    private var hero: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#D15B40"), Color(hex: "#A93F29")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 78, height: 78)
                    .rotationEffect(.degrees(-4))
                    .shadow(color: Color.seal.opacity(0.24), radius: 16, x: 0, y: 10)
                Text("名")
                    .font(.serif(42))
                    .foregroundColor(Color(hex: "#FFF8EE"))
                    .rotationEffect(.degrees(-4))
            }
            .padding(.top, 34)
            .padding(.bottom, 20)

            Text("改名吧")
                .font(.serif(44))
                .foregroundColor(.ink)
                .tracking(2)
            Text("MING STUDIO")
                .font(.system(size: 10, weight: .bold))
                .tracking(2.6)
                .foregroundColor(.gold)
                .padding(.top, 8)
            Text("A naming companion for new beginnings.")
                .font(.system(size: 14))
                .foregroundColor(.muted)
                .padding(.top, 14)
        }
        .frame(maxWidth: .infinity)
    }

    private var developerCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                Text("DESIGNED & DEVELOPED BY")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.6)
                    .foregroundColor(Color(hex: "#D6AE6A"))
                Spacer(minLength: 8)
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: "#D6AE6A").opacity(0.85))
            }

            Text("iamnewkay")
                .font(.serif(36, weight: .semibold))
                .tracking(0.6)
                .foregroundColor(Color(hex: "#F8F2E6"))
                .padding(.top, 12)

            Text("Founder & Developer · MING STUDIO")
                .font(.system(size: 12, weight: .medium))
                .tracking(0.4)
                .foregroundColor(Color.white.opacity(0.7))
                .padding(.top, 4)

            Rectangle()
                .fill(Color(hex: "#D6AE6A").opacity(0.32))
                .frame(height: 1)
                .padding(.top, 18)

            Text("Designing quiet software for meaningful moments.")
                .font(.system(size: 14))
                .lineSpacing(5)
                .foregroundColor(Color.white.opacity(0.8))
                .padding(.top, 16)

            HStack(spacing: 8) {
                studioPill("iOS")
                studioPill("SwiftUI")
                studioPill("Independent")
            }
            .padding(.top, 16)
        }
        .padding(18)
        .background(
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "#2A352D"), Color(hex: "#17201B")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [Color(hex: "#D6AE6A").opacity(0.18), Color.clear],
                    center: .topTrailing,
                    startRadius: 0,
                    endRadius: 240
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.white.opacity(0.06), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.2), radius: 18, x: 0, y: 10)
    }

    private func studioPill(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .tracking(0.5)
            .foregroundColor(Color.white.opacity(0.78))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.white.opacity(0.07))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private var quoteCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("A NAME IS A GIFT")
                .font(.system(size: 10, weight: .bold))
                .tracking(1.6)
                .foregroundColor(.gold)

            Text("“")
                .font(.serif(46))
                .foregroundColor(.gold.opacity(0.55))
                .frame(height: 38, alignment: .top)
                .padding(.top, 4)

            Text("A name is the first gift we give to a new life — and sometimes, the second chance we give ourselves.")
                .font(.serif(21, weight: .medium))
                .lineSpacing(7)
                .foregroundColor(.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("— iamnewkay")
                .font(.system(size: 12, weight: .medium))
                .tracking(0.5)
                .foregroundColor(.muted)
                .padding(.top, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(radius: 24, padding: 18)
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("DETAILS")
                .font(.system(size: 10, weight: .bold))
                .tracking(1.6)
                .foregroundColor(.gold)
                .padding(.bottom, 4)

            detailRow("Version", version)
            Divider().background(Color.line)
            detailRow("Platform", "iOS 15+")
            Divider().background(Color.line)
            detailRow("Craft", "SwiftUI")
            Divider().background(Color.line)

            Button {
                openURL(sourceURL)
            } label: {
                HStack(spacing: 10) {
                    Text("Source")
                        .font(.system(size: 13))
                        .foregroundColor(.muted)
                    Spacer(minLength: 8)
                    Text("github.com/ianewkay-byte/gaimingba")
                        .font(.system(size: 11))
                        .foregroundColor(.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.gold)
                }
                .padding(.vertical, 13)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .cardStyle(radius: 24, padding: 18)
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.muted)
            Spacer(minLength: 8)
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.ink)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 13)
    }

    private var footer: some View {
        VStack(spacing: 6) {
            Text("© 2026 iamnewkay. All rights reserved.")
                .font(.system(size: 11))
                .foregroundColor(.muted)
            Text("Made with care, in SwiftUI.")
                .font(.serif(12, weight: .medium))
                .tracking(0.6)
                .foregroundColor(.gold)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 26)
    }
}
