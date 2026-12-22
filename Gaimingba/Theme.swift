import SwiftUI
import Foundation

extension UIColor {
    convenience init(hex: String) {
        var value: UInt64 = 0
        Scanner(string: hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)).scanHexInt64(&value)
        let r = CGFloat((value >> 16) & 0xFF) / 255
        let g = CGFloat((value >> 8) & 0xFF) / 255
        let b = CGFloat(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}

extension Color {
    static func dynamic(light: String, dark: String) -> Color {
        Color(UIColor { trait in
            UIColor(hex: trait.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static let paper = dynamic(light: "#F5EFE4", dark: "#111512")
    static let surface = dynamic(light: "#FFFDF8", dark: "#1A211C")
    static let surface2 = dynamic(light: "#F2EADC", dark: "#232B25")
    static let inputBG = dynamic(light: "#FBF7EF", dark: "#141A16")
    static let ink = dynamic(light: "#20241F", dark: "#F3EEE2")
    static let ink2 = dynamic(light: "#4B4F46", dark: "#CAC5B9")
    static let muted = dynamic(light: "#82877C", dark: "#92988E")
    static let line = dynamic(light: "#E4DDD0", dark: "#343C36")
    static let tagBG = dynamic(light: "#F7E9E4", dark: "#3A3028")
    static let seal = dynamic(light: "#B84830", dark: "#D66B52")
    static let gold = dynamic(light: "#B88A4A", dark: "#D6AE6A")
    static let jade = dynamic(light: "#3E6F5C", dark: "#84B49E")
    static let darkCard = Color(hex: "#1C2620")
    static let onDark = Color(hex: "#F7F1E5")

    static let elementColors: [String: Color] = [
        "木": Color(hex: "#4F8B5C"),
        "火": Color(hex: "#C75A43"),
        "土": Color(hex: "#B58A4F"),
        "金": Color(hex: "#9D917D"),
        "水": Color(hex: "#3F718B"),
    ]

    static func element(_ name: String) -> Color {
        elementColors[name] ?? gold
    }

    init(hex: String) {
        self.init(UIColor(hex: hex))
    }
}

extension Font {
    static func serif(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct CardModifier: ViewModifier {
    var radius: CGFloat = 22
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.surface)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.line, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.045), radius: 12, x: 0, y: 7)
    }
}

extension View {
    func cardStyle(radius: CGFloat = 22, padding: CGFloat = 16) -> some View {
        modifier(CardModifier(radius: radius, padding: padding))
    }
}

struct BackgroundView: View {
    var body: some View {
        ZStack {
            Color.paper.ignoresSafeArea()
            RadialGradient(
                colors: [Color.gold.opacity(0.14), Color.clear],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 360
            )
            .ignoresSafeArea()
            RadialGradient(
                colors: [Color.jade.opacity(0.09), Color.clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 300
            )
            .ignoresSafeArea()
        }
    }
}

struct SectionTitle: View {
    let no: String
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(no)
                .font(.system(size: 10, weight: .heavy))
                .tracking(1)
                .foregroundColor(.gold)
            Text(title)
                .font(.serif(19))
                .foregroundColor(.ink)
            Spacer(minLength: 8)
            if let trailing = trailing {
                Text(trailing)
                    .font(.system(size: 11))
                    .foregroundColor(.muted)
            }
        }
    }
}

struct TagChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(.ink2)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.tagBG)
            .clipShape(Capsule())
            .lineLimit(1)
    }
}

struct ScoreRing: View {
    let value: Int
    var size: CGFloat = 54

    private var color: Color {
        value >= 90 ? Color.seal : value >= 85 ? Color.gold : Color.jade
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.line, lineWidth: 4)
            Circle()
                .trim(from: 0, to: max(0.02, min(1, CGFloat(value) / 100)))
                .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(value)")
                .font(.system(size: size * 0.32, weight: .heavy))
                .foregroundColor(.ink)
                .monospacedDigit()
        }
        .frame(width: size, height: size)
        .accessibilityLabel("综合评分 \(value) 分")
    }
}

struct ElementBars: View {
    let pct: [String: Int]
    var large: Bool = false
    var onDark: Bool = false

    private var labelColor: Color { onDark ? Color.white.opacity(0.62) : Color.muted }
    private var trackColor: Color { onDark ? Color.white.opacity(0.12) : Color.line.opacity(0.75) }

    var body: some View {
        VStack(spacing: large ? 10 : 6) {
            ForEach(ELS, id: \.self) { el in
                HStack(spacing: 8) {
                    Text(el)
                        .font(.system(size: large ? 12 : 11))
                        .foregroundColor(labelColor)
                        .frame(width: 16, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(trackColor)
                            Capsule()
                                .fill(Color.element(el))
                                .frame(width: max(6, geo.size.width * CGFloat(pct[el] ?? 0) / 100))
                        }
                    }
                    .frame(height: 5)
                    Text("\(pct[el] ?? 0)%")
                        .font(.system(size: large ? 12 : 11))
                        .foregroundColor(labelColor)
                        .monospacedDigit()
                        .frame(width: 38, alignment: .trailing)
                }
                .frame(height: large ? 18 : 14)
            }
        }
    }
}
