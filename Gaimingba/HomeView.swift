import SwiftUI
import Foundation

struct HomeView: View {
    @Binding var mode: String
    @Binding var surname: String
    @Binding var gender: String
    @Binding var birthDate: Date
    @Binding var currentName: String
    @Binding var styles: Set<String>
    @Binding var banned: String
    let favoriteCount: Int
    let onSubmit: () -> Void
    let onFavorites: () -> Void
    let onAbout: () -> Void
    let remainingUses: Int
    let isUnlocked: Bool
    let unlockPrice: String
    let onUnlock: () -> Void

    private var surnameBinding: Binding<String> {
        Binding(
            get: { surname },
            set: { surname = String(han($0).prefix(2)) }
        )
    }

    private var currentBinding: Binding<String> {
        Binding(
            get: { currentName },
            set: { currentName = String(han($0).prefix(2)) }
        )
    }

    private var bannedBinding: Binding<String> {
        Binding(
            get: { banned },
            set: { banned = String(han($0).prefix(4)) }
        )
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                hero
                modeSwitch
                    .padding(.top, 22)
                formCard
                    .padding(.top, 14)
                foot
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
            .padding(.bottom, 46)
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 9) {
                Text("名")
                    .font(.serif(18))
                    .foregroundColor(Color(hex: "#FFF8EE"))
                    .frame(width: 31, height: 31)
                    .background(Color.seal)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .shadow(color: Color.seal.opacity(0.22), radius: 6, x: 0, y: 4)
                Text("MING STUDIO")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(.muted)
                Spacer(minLength: 8)
                Button(action: onFavorites) {
                    Text("收藏 \(favoriteCount)")
                        .font(.system(size: 12))
                        .foregroundColor(.ink2)
                        .padding(.horizontal, 13)
                        .frame(height: 44)
                        .background(Color.surface)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.line, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button(action: onAbout) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(.ink2)
                        .frame(width: 44, height: 44)
                        .background(Color.surface)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 34)

            Text(mode == "baby" ? "为新生，" : "换一个名字，")
                .font(.serif(40))
                .foregroundColor(.ink)
            Text(mode == "baby" ? "取一个好名字。" : "换一种气韵。")
                .font(.serif(40))
                .foregroundColor(.seal)
                .padding(.top, 2)

            Text("结合八字五行、三才五格、字义与音律，从传统命名文化里挑选更合适的名字。")
                .font(.system(size: 14))
                .lineSpacing(5)
                .foregroundColor(.muted)
                .padding(.top, 15)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 4)
    }

    private var modeSwitch: some View {
        HStack(spacing: 4) {
            modeButton("baby", "新生儿起名")
            modeButton("adult", "成人改名")
        }
        .padding(4)
        .background(Color.surface2)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.line, lineWidth: 1))
    }

    private func modeButton(_ value: String, _ title: String) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { mode = value }
        } label: {
            Text(title)
                .font(.system(size: 14, weight: mode == value ? .bold : .medium))
                .foregroundColor(mode == value ? Color.paper : Color.muted)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(mode == value ? Color.ink : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("01")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1)
                    .foregroundColor(.gold)
                Text(mode == "baby" ? "宝宝的信息" : "你的信息")
                    .font(.serif(21))
                    .foregroundColor(.ink)
                Spacer(minLength: 8)
                Text("用于排盘与候选筛选")
                    .font(.system(size: 11))
                    .foregroundColor(.muted)
                    .lineLimit(1)
            }

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    fieldLabel(mode == "baby" ? "宝宝姓氏" : "姓氏")
                    TextField("如：林", text: surnameBinding)
                        .textFieldStyle(.plain)
                        .font(.system(size: 16))
                        .foregroundColor(.ink)
                        .disableAutocorrection(true)
                        .padding(.horizontal, 13)
                        .frame(height: 47)
                        .background(Color.inputBG)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line, lineWidth: 1))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 7) {
                    fieldLabel("性别")
                    HStack(spacing: 3) {
                        genderButton("m", "男")
                        genderButton("f", "女")
                        genderButton("n", "中性")
                    }
                    .padding(3)
                    .frame(height: 47)
                    .background(Color.surface2)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line, lineWidth: 1))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    fieldLabel("出生日期")
                    DatePicker("", selection: $birthDate, in: ...Date(), displayedComponents: .date)
                        .labelsHidden()
                        .datePickerStyle(.compact)
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .frame(height: 47)
                        .background(Color.inputBG)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line, lineWidth: 1))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 7) {
                    fieldLabel("出生时间")
                    DatePicker("", selection: $birthDate, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .datePickerStyle(.compact)
                        .environment(\.locale, Locale(identifier: "zh_CN"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10)
                        .frame(height: 47)
                        .background(Color.inputBG)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line, lineWidth: 1))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if mode == "adult" {
                VStack(alignment: .leading, spacing: 7) {
                    fieldLabel("现用名（选填，不含姓）")
                    TextField("如：小明", text: currentBinding)
                        .textFieldStyle(.plain)
                        .font(.system(size: 16))
                        .foregroundColor(.ink)
                        .disableAutocorrection(true)
                        .padding(.horizontal, 13)
                        .frame(height: 47)
                        .background(Color.inputBG)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line, lineWidth: 1))
                    Text("有相同用字时，候选名会优先考虑“承旧名一字”。")
                        .font(.system(size: 10))
                        .foregroundColor(.muted)
                }
            }

            VStack(alignment: .leading, spacing: 9) {
                fieldLabel("名字气质")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 68), spacing: 8)], spacing: 8) {
                    ForEach(DataPack.shared.styles, id: \.self) { style in
                        Button {
                            if styles.contains(style) {
                                styles.remove(style)
                            } else {
                                styles.insert(style)
                            }
                        } label: {
                            Text(style)
                                .font(.system(size: 13, weight: styles.contains(style) ? .semibold : .regular))
                                .foregroundColor(styles.contains(style) ? Color.paper : Color.ink2)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(styles.contains(style) ? Color.ink : Color.surface2)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(styles.contains(style) ? Color.clear : Color.line, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 7) {
                fieldLabel("避讳字（选填）")
                TextField("如：长辈名字中的字", text: bannedBinding)
                    .textFieldStyle(.plain)
                    .font(.system(size: 16))
                    .foregroundColor(.ink)
                    .disableAutocorrection(true)
                    .padding(.horizontal, 13)
                    .frame(height: 47)
                    .background(Color.inputBG)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line, lineWidth: 1))
            }

            usageCard

            Button(action: onSubmit) {
                HStack(spacing: 12) {
                    Text(mode == "baby" ? "开始起名" : "开始改名")
                        .font(.system(size: 16, weight: .bold))
                        .tracking(0.6)
                    Text("→")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(.gold)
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
            .padding(.top, 2)

            Text("生成 12 个候选名 · 按五行、五格、音义综合排序")
                .font(.system(size: 11))
                .foregroundColor(.muted)
                .frame(maxWidth: .infinity)
        }
        .cardStyle(radius: 26, padding: 16)
    }


    private var usageCard: some View {
        HStack(spacing: 10) {
            Image(systemName: isUnlocked ? "checkmark.seal.fill" : "gift")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isUnlocked ? .jade : .gold)
            VStack(alignment: .leading, spacing: 2) {
                Text(isUnlocked ? "已永久解锁" : "免费体验")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.ink)
                Text(isUnlocked ? "无限次生成，感谢支持。" : remainingUses > 0 ? "每次生成或换一批消耗 1 次，还可使用 \(remainingUses) 次" : "免费次数已用完，解锁后无限使用")
                    .font(.system(size: 10))
                    .foregroundColor(.muted)
                    .lineLimit(2)
            }
            Spacer(minLength: 8)
            if !isUnlocked {
                Button(action: onUnlock) {
                    Text("\(unlockPrice) 解锁")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(hex: "#FFF8EE"))
                        .padding(.horizontal, 12)
                        .frame(height: 44)
                        .background(Color.seal)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(Color.surface2)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.line, lineWidth: 1))
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .tracking(0.2)
            .foregroundColor(.muted)
    }

    private func genderButton(_ value: String, _ title: String) -> some View {
        Button {
            gender = value
        } label: {
            Text(title)
                .font(.system(size: 13, weight: gender == value ? .bold : .regular))
                .foregroundColor(gender == value ? Color.ink : Color.muted)
                .frame(maxWidth: .infinity)
                .frame(height: 39)
                .background(gender == value ? Color.surface : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .shadow(color: gender == value ? Color.black.opacity(0.08) : Color.clear, radius: 3, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }

    private var foot: some View {
        VStack(spacing: 5) {
            Text("改名吧")
                .font(.serif(12, weight: .semibold))
                .tracking(1.8)
                .foregroundColor(.gold)
            Text("依据传统命理与姓名文化规则推算，仅供起名参考。")
                .font(.system(size: 11))
                .foregroundColor(.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 26)
    }
}
