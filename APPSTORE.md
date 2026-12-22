# 改名吧 · App Store 上架清单

## 产品定位

不要以“算命/预测命运”为主标题。建议定位为：

- 名称：`改名吧 - 起名与姓名文化`
- 副标题：`新生儿起名 · 成人改名`
- 分类：`Utilities` 或 `Lifestyle`
- 关键词：`起名,改名,姓名,五行,三才五格,宝宝起名,新生儿`
- 审核备注：`本 App 是中文姓名文化参考工具，内容为传统文化规则与字义音律分析，不提供医疗、金融或命运预测承诺。`

App Store 审核指南 4.3(b) 把 fortune telling 列为成熟且饱和的品类；新提交需要有明显差异化。本 App 的差异点是：新生儿/成人双场景、成人“承旧名一字”、本地排盘与五格可视化、完整用字解析、简洁的中式纸感设计。提交时要强调这些，而不是只写“命理大师”。

## 必须准备

- Apple Developer Program 账号
- App Store Connect App 记录
- Bundle ID：`com.yg.gaimingba`
- 隐私政策 URL：`https://github.com/ianewkay-byte/gaimingba/blob/main/PRIVACY.md`
- 支持 URL：`https://github.com/ianewkay-byte/gaimingba/issues`
- App 隐私问卷：选择 `Data Not Collected`
- 出口合规：`ITSAppUsesNonExemptEncryption = false`（项目已设置）
- 截图：6.7 寸、6.5 寸、5.5 寸（至少覆盖首页、结果、详解、付费页）
- 审核备注里说明：免费 10 次，之后通过非消耗型内购永久解锁

## 内购项目

在 App Store Connect → 你的 App → App 内购买项目 中新建：

- 类型：`非消耗型项目`（Non-Consumable）
- 产品 ID：`com.yg.gaimingba.lifetime`
- 参考名称：`Lifetime Unlock`
- 显示名称：`永久解锁`
- 描述：`一次购买，永久解锁全部起名、换一批与详解功能。`
- 价格：`¥2`。App Store Connect 有 900 多个价格点，中国区按人民币价格点选择；如果界面没有 ¥2，选最接近的可用档位。
- 审核截图：把付费页截图上传
- 状态：提交 App 版本前，把内购项目一并提交审核

代码里的产品 ID 是 `PurchaseManager.productID`。如果 App Store Connect 里用了别的 ID，要同步修改这个常量。

## 付费逻辑

- 免费额度：10 次
- 计次：每次成功生成一批名字算 1 次；“换一批”也算 1 次
- 第 11 次：弹出付费页
- 解锁后：无限次生成
- 购买方式：StoreKit 2 非消耗型内购
- 恢复购买：付费页提供“恢复购买”
- 不接支付宝/微信/外链支付

## 审核注意

- 免费次数用完时，仍然要让用户看到付费页和恢复购买入口。
- 付费页必须写清“非订阅 · 一次付费 · 通过 App Store 结算”。
- 不要把“命理”写成确定性结果；使用“传统文化参考”。
- 隐私政策、支持 URL 要保持可访问。
- 内购项目要随 App 版本一起提交，否则审核时可能看不到商品。

## 价格与佣金

中国区 App Store（2026 年 3 月 15 日后）：

- 标准佣金：25%
- App Store Small Business Program / Mini Apps Partner Program 等符合条件：12%
- ¥2 在 12% 档下，税前约为 ¥1.76；在 25% 档下约为 ¥1.50（未计当地税费）

建议加入 App Store Small Business Program（年收入 100 万美元以下）。
